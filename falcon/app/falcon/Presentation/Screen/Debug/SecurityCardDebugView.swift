//
//  SecurityCardDebugView.swift
//  falcon
//
//  Created by Daniel Mankowski on 18/11/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import SwiftUI
import UIKit

/// Debug screen that runs libwallet's security card calls and shows what each one did.
struct SecurityCardDebugView: View {

    private enum Constants {
        // Under this many seconds left, the countdown warns that the challenge is about to expire.
        static let expiringSoonInSeconds = 20
    }

    private enum Palette {
        static let secondary = Color(uiColor: MuunTheme.Color.Text.bodySecondary)
        static let action = Color(uiColor: MuunTheme.Color.Text.action)
        static let success = Color(uiColor: MuunTheme.Color.Text.success)
        static let warning = Color(uiColor: MuunTheme.Color.Text.warning)
        static let error = Color(uiColor: MuunTheme.Color.Text.error)
    }

    @StateObject private var viewModel = SecurityCardDebugViewModel()
    @State private var isLogCopied = false

    var body: some View {
        List {
            pairingSection
            logSection
        }
        .listStyle(.insetGrouped)
        .navigationTitle("Security card")
        .animation(.default, value: viewModel.isRunning)
        .alert("Log copied", isPresented: $isLogCopied) {
            Button("OK", role: .cancel) {}
        }
        .onChange(of: viewModel.log.count) { _ in
            playHaptic(for: viewModel.log.last?.kind)
        }
    }

    /// Lets the user feel how a run ended, since Houston answers after the NFC sheet closes.
    private func playHaptic(for kind: SecurityCardDebugViewModel.LogKind?) {
        switch kind {
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .failure:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .info, .warning, nil:
            break
        }
    }

    private var pairingSection: some View {
        Section {
            pairingChallengeStatus
            if viewModel.isRunning {
                runningRow
            }
            Button {
                viewModel.pairRequestChallenge()
            } label: {
                Label("Request pairing challenge", systemImage: "arrow.down.circle")
            }
            .disabled(!viewModel.canStartRun)
            Button {
                viewModel.pairSignAndSubmitChallenge()
            } label: {
                Label("Tap card to sign and submit", systemImage: "wave.3.right")
            }
            .disabled(!viewModel.canStartRun)
        } header: {
            Text("Pairing")
        } footer: {
            Text(
                "Sign and submit requests a new pairing challenge by itself when none is fresh. "
                    + "While a run waits for the card, pressing a button drops it. While a run "
                    + "reads the card or talks to Houston, the buttons wait for it to finish."
            )
        }
    }

    @ViewBuilder
    private var pairingChallengeStatus: some View {
        switch viewModel.pairingChallenge {
        case .active(let deadline):
            TimelineView(.periodic(from: .now, by: 1)) { context in
                let secondsLeft = deadline.timeIntervalSince(context.date).rounded(.up)
                countdownRow(secondsLeft: Int(secondsLeft))
            }
        case .consumed:
            statusRow(
                "Pairing challenge consumed",
                detail: "The last submit used it, so libwallet no longer stores it",
                systemImage: "tray",
                color: Palette.secondary
            )
        case .unknown:
            statusRow(
                "Pairing challenge unknown",
                detail: "libwallet may store one from before. "
                    + "Request one, or let sign and submit do it",
                systemImage: "questionmark.circle.fill",
                color: Palette.warning
            )
        }
    }

    @ViewBuilder
    private func countdownRow(secondsLeft: Int) -> some View {
        if secondsLeft > 0 {
            let color = secondsLeft <= Constants.expiringSoonInSeconds
                ? Palette.warning
                : Palette.success
            let lifetime = SecurityCardDebugViewModel.challengeLifetimeInSeconds
            VStack(spacing: MuunTheme.Spacing.xs) {
                HStack(spacing: MuunTheme.Spacing.sm) {
                    Image(systemName: "timer")
                        .foregroundColor(color)
                    VStack(alignment: .leading, spacing: MuunTheme.Spacing.xs2) {
                        Text("Pairing challenge active")
                        Text("Houston accepts it for")
                            .font(.caption)
                            .foregroundColor(Palette.secondary)
                    }
                    Spacer()
                    Text(String(format: "%02d:%02d", secondsLeft / 60, secondsLeft % 60))
                        .font(.system(.title2, design: .monospaced))
                        .foregroundColor(color)
                }
                ProgressView(value: min(Double(secondsLeft), lifetime), total: lifetime)
                    .tint(color)
            }
        } else {
            statusRow(
                "Pairing challenge expired",
                detail: "The next sign and submit requests a new one",
                systemImage: "clock.badge.exclamationmark",
                color: Palette.error
            )
        }
    }

    private var runningRow: some View {
        HStack(spacing: MuunTheme.Spacing.sm) {
            ProgressView()
            VStack(alignment: .leading, spacing: MuunTheme.Spacing.xs2) {
                Text("Running")
                    .foregroundColor(Palette.action)
                Text(viewModel.log.last?.text ?? "")
                    .font(.caption)
                    .foregroundColor(Palette.secondary)
            }
        }
    }

    private var logSection: some View {
        Section {
            if viewModel.log.isEmpty {
                Text("Nothing ran yet")
                    .foregroundColor(Palette.secondary)
            }
            // Newest first, so the latest line sits right under the buttons.
            ForEach(viewModel.log.indices.reversed(), id: \.self) { index in
                let entry = viewModel.log[index]
                Text(entry.text)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(color(for: entry.kind))
                    .fontWeight(index == viewModel.log.count - 1 ? .bold : .regular)
                    .textSelection(.enabled)
            }
        } header: {
            HStack {
                Text("Log, newest first (\(viewModel.log.count))")
                Spacer()
                Button {
                    UIPasteboard.general.string = viewModel.log
                        .map(\.text)
                        .joined(separator: "\n")
                    isLogCopied = true
                } label: {
                    Label("Copy", systemImage: "doc.on.doc")
                }
                .disabled(viewModel.log.isEmpty)
                Button(role: .destructive) {
                    viewModel.clearLog()
                } label: {
                    Label("Clear", systemImage: "trash")
                }
                .disabled(viewModel.log.isEmpty)
            }
        }
    }

    private func statusRow(
        _ title: String,
        detail: String,
        systemImage: String,
        color: Color
    ) -> some View {
        HStack(spacing: MuunTheme.Spacing.sm) {
            Image(systemName: systemImage)
                .foregroundColor(color)
            VStack(alignment: .leading, spacing: MuunTheme.Spacing.xs2) {
                Text(title)
                Text(detail)
                    .font(.caption)
                    .foregroundColor(Palette.secondary)
            }
        }
    }

    /// The color of a log line of `kind`, or nil to keep the default text color.
    private func color(for kind: SecurityCardDebugViewModel.LogKind) -> Color? {
        switch kind {
        case .info:
            return nil
        case .success:
            return Palette.success
        case .warning:
            return Palette.warning
        case .failure:
            return Palette.error
        }
    }
}
