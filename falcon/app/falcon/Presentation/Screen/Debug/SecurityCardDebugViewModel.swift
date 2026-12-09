//
//  SecurityCardDebugViewModel.swift
//  falcon
//
//  Created by Daniel Mankowski on 18/11/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Combine
import Foundation
import RxSwift

/// Runs libwallet's security card calls for the debug screen, one at a time, and logs what each
/// run did and what it left of the challenges libwallet stores.
final class SecurityCardDebugViewModel: ObservableObject, Resolver {

    /// What the screen knows about the pairing challenge libwallet stores.
    enum PairingChallenge {
        /// A pairing challenge is stored, and Houston accepts it until the deadline.
        case active(deadline: Date)
        /// A submit used the pairing challenge, so libwallet no longer stores it.
        case consumed
        /// The screen cannot tell whether libwallet stores a pairing challenge: one may come from
        /// before the screen opened, or from a run that stopped halfway.
        case unknown
    }

    /// Whether a log line reports progress, a success, a warning or a failure.
    enum LogKind {
        case info
        case success
        case warning
        case failure
    }

    /// A line of the log.
    struct LogEntry {
        let text: String
        let kind: LogKind
    }

    /// How far the run in flight got, which says what it may have done to the stored challenge.
    private enum RunProgress {
        case idle
        case requestingPairingChallenge
        case waitingForCard
        case readingCard
        case refreshingPairingChallenge
        case submittingPairingChallenge
    }

    /// Houston's challenge lifetime, which libwallet's pendingPairChallengeTTLSeconds mirrors.
    static let challengeLifetimeInSeconds: TimeInterval = 90

    private static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ss"
        return formatter
    }()

    @Published private(set) var log: [LogEntry] = []
    @Published private(set) var pairingChallenge: PairingChallenge = .unknown
    @Published private var runProgress: RunProgress = .idle

    var isRunning: Bool {
        runProgress != .idle
    }

    /// Whether a button may start a run: nothing runs, or the run in flight only waits for the
    /// card and can be dropped.
    var canStartRun: Bool {
        runProgress == .idle || runProgress == .waitingForCard
    }

    private let walletService: WalletService = resolve()
    private let pairSignAndSubmitChallengeAction = PairSignAndSubmitChallengeAction()
    private var runDisposable: Disposable?

    deinit {
        runDisposable?.dispose()
    }

    /// Empties the screen's log. The console keeps every line.
    func clearLog() {
        log.removeAll()
    }

    /// Requests a pairing challenge, which libwallet stores until a tap signs it.
    func pairRequestChallenge() {
        guard startRun(.requestingPairingChallenge, "Requesting a pairing challenge") else {
            return
        }
        runDisposable = walletService.pairRequestChallenge()
            .subscribeOn(Scheduler.backgroundScheduler)
            .observeOn(Scheduler.foregroundScheduler)
            .subscribe(
                onCompleted: { [weak self] in
                    guard let self else { return }
                    self.pairingChallenge = .active(
                        deadline: Date() + Self.challengeLifetimeInSeconds
                    )
                    self.runProgress = .idle
                    self.append("Pairing challenge requested, libwallet stored it", .success)
                },
                onError: { [weak self] error in
                    self?.failRun(error)
                }
            )
    }

    /// Taps the card to sign the stored pairing challenge and submits it. libwallet requests a
    /// new pairing challenge first when none is fresh.
    func pairSignAndSubmitChallenge() {
        guard startRun(.waitingForCard, "Pairing the card, hold it near the phone") else {
            return
        }
        // No subscribeOn: it would defer the dispose, so a dropped run could close the NFC sheet
        // that the next run just opened.
        runDisposable = pairSignAndSubmitChallengeAction.run()
            .observeOn(Scheduler.foregroundScheduler)
            .subscribe(
                onNext: { [weak self] step in
                    self?.handle(step)
                },
                onError: { [weak self] error in
                    self?.failRun(error)
                },
                onCompleted: { [weak self] in
                    self?.runProgress = .idle
                }
            )
    }

    /// Starts a run at `progress`, or returns false while another run reads the card or talks to
    /// Houston.
    private func startRun(_ progress: RunProgress, _ line: String) -> Bool {
        guard canStartRun else {
            append(
                "A run is reading the card or talking to Houston, wait for it to finish",
                .warning
            )
            return false
        }

        // A run waiting for the card can wait forever, e.g. when the NFC sheet is cancelled, so a
        // new one drops it. Only that one: once a card is tapped, libwallet may call Houston, and
        // that call finishes even when its run is dropped, changing the stored challenge under
        // the next run.
        if runProgress == .waitingForCard {
            runDisposable?.dispose()
            append("Dropped the run waiting for the card", .warning)
        }
        runProgress = progress
        append(line)
        return true
    }

    private func handle(_ step: PairSignAndSubmitChallengeAction.Step) {
        switch step {
        case .cardDetected:
            runProgress = .readingCard
            append("Card detected")
        case .progress(.refreshingChallenge):
            runProgress = .refreshingPairingChallenge
            pairingChallenge = .active(deadline: Date() + Self.challengeLifetimeInSeconds)
            append("No fresh pairing challenge was stored, so libwallet is requesting a new one")
        case .progress(.challengeSigned):
            runProgress = .submittingPairingChallenge
            append("The card signed the pairing challenge, libwallet is submitting it to Houston")
        case .progress(.completed(let isKnownProvider, let isCardAlreadyUsed)):
            pairingChallenge = .consumed
            let flags = "isKnownProvider=\(isKnownProvider), isCardAlreadyUsed=\(isCardAlreadyUsed)"
            append("Paired: \(flags)", .success)
        }
    }

    private func failRun(_ error: Error) {
        pairingChallenge = pairingChallengeLeft(by: runProgress)
        runProgress = .idle
        append("Failed: \(describe(error))", .failure)
    }

    /// What a run that failed at `progress` leaves of the stored pairing challenge.
    private func pairingChallengeLeft(by progress: RunProgress) -> PairingChallenge {
        switch progress {
        case .idle, .waitingForCard, .readingCard, .requestingPairingChallenge:
            return pairingChallenge
        case .refreshingPairingChallenge:
            return .unknown
        case .submittingPairingChallenge:
            // libwallet clears the pairing challenge once it submits it, whatever Houston answers.
            return .consumed
        }
    }

    private func describe(_ error: Error) -> String {
        let kind = (error as? MuunError)?.kind
        if let grpcError = kind as? LibwalletGrpcError, let detail = grpcError.errorDetail {
            return "libwallet \(detail.code) (\(detail.libwalletCode)): \(detail.developerMessage)"
        }
        if let developerError = kind as? DeveloperError {
            return "Houston \(developerError.errorCode): \(developerError.message)"
        }
        return error.localizedDescription
    }

    private func append(_ line: String, _ kind: LogKind = .info) {
        Logger.log(.debug, "Security card debug: \(line)")
        log.append(
            LogEntry(text: "\(Self.timeFormatter.string(from: Date())) \(line)", kind: kind)
        )
    }
}
