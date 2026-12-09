//
//  BackgroundActionsScheduler.swift
//  falcon
//
//  Created by Tobias Brandy on 06/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import BackgroundTasks
import Libwallet
import NIO
import RxBlocking
import RxSwift

/// Asks iOS for the wakes Libwallet's background actions need, and runs the due background actions
/// on every wake: a refresh or processing task launch, or the app in the foreground once the sync
/// completed.
final class BackgroundActionsScheduler:
    NSObject, App_provided_dataIOSBackgroundActionsBridgeProtocol {

    private enum Constants {
        static let pendingRequestsTimeoutInSeconds: TimeInterval = 1
        static let backgroundTaskName = "background_actions"
    }

    private let walletService: WalletService
    private let taskScheduler: BGTaskSchedulerAdapter
    private let application: UIApplicationAdapter

    init(
        walletService: WalletService,
        taskScheduler: BGTaskSchedulerAdapter,
        application: UIApplicationAdapter
    ) {
        self.walletService = walletService
        self.taskScheduler = taskScheduler
        self.application = application
    }

    /// Registers the launch handlers, which iOS requires on every launch before
    /// didFinishLaunching returns.
    func registerLaunchHandlers() {
        for taskType in BackgroundActionsTaskType.allCases {
            // On main, so a launch starts only after didFinishLaunching has set up libwallet.
            let registered = taskScheduler.register(
                forTaskWithIdentifier: taskType.identifier,
                using: DispatchQueue.main
            ) { task in
                self.launchBackgroundTask(taskType, task)
            }

            if !registered {
                let message = "\(taskType.identifier) is not a permitted background task"
                Logger.log(error: NSError(domain: message, code: 1))
                assertionFailure(message)
            }
        }
    }

    func scheduleRefreshWake(_ minDelayMillis: Int64) throws {
        try scheduleWake(.refresh, minDelayMillis: minDelayMillis)
    }

    func scheduleProcessingWake(_ minDelayMillis: Int64) throws {
        try scheduleWake(.processing, minDelayMillis: minDelayMillis)
    }

    func cancelRefreshWake() throws {
        taskScheduler.cancel(
            taskRequestWithIdentifier: BackgroundActionsTaskType.refresh.identifier
        )
    }

    func cancelProcessingWake() throws {
        taskScheduler.cancel(
            taskRequestWithIdentifier: BackgroundActionsTaskType.processing.identifier
        )
    }

    private func launchBackgroundTask(
        _ taskType: BackgroundActionsTaskType,
        _ task: BGTaskAdapter
    ) {
        let executionContext = taskType.executionContext

        let run = BackgroundActionsRunReport(executionContext: executionContext)
        run.reportStarted(application.backgroundRefreshStatus)

        // The launch consumed the request. Until the run dates a new one, this one is the retry.
        do {
            try taskScheduler.submit(taskType.request(earliestBeginDate: nil))
        } catch {
            Logger.log(error: MuunError(error))
        }

        let call = walletService.runDueBackgroundActions(
            executionContext,
            timeoutInSeconds: executionContext.timeoutInSeconds
        )

        task.expirationHandler = {
            call.cancel()
        }

        call.response.whenSuccess {
            run.reportSuccess()
            task.setTaskCompleted(success: true)
        }

        call.response.whenFailure { error in
            run.reportFailure(error)
            task.setTaskCompleted(success: false)
        }
    }

    /// Runs the due background actions. libwallet queues it behind any run in flight.
    func runNow() {
        let run = BackgroundActionsRunReport(executionContext: .foreground)
        run.reportStarted(application.backgroundRefreshStatus)

        let call = walletService.runDueBackgroundActions(
            .foreground,
            timeoutInSeconds: BackgroundActionsExecutionContext.foreground.timeoutInSeconds
        )

        // Lets a run the user leaves stop cleanly.
        let backgroundTask = UIBackgroundTask(application, Constants.backgroundTaskName) {
            call.cancel()
        }

        // The end is reported before the background task ends, as iOS may then suspend the app.
        call.response.whenFailure { error in
            run.reportFailure(error)
        }

        call.response.whenSuccess {
            run.reportSuccess()
        }

        call.response.whenComplete { _ in
            backgroundTask.end()
        }
    }

    /// Submits a request unless one is pending, except a dated ask replaces an undated request.
    /// Every submit restarts the request's window.
    private func scheduleWake(_ taskType: BackgroundActionsTaskType, minDelayMillis: Int64) throws {
        let earliestBeginDate = minDelayMillis > 0
            ? Date(timeIntervalSinceNow: TimeInterval(minDelayMillis) / 1000)
            : nil

        if let pending = try pendingRequest(taskType),
           pending.earliestBeginDate != nil || earliestBeginDate == nil {
            return
        }

        do {
            try taskScheduler.submit(taskType.request(earliestBeginDate: earliestBeginDate))
        } catch BGTaskScheduler.Error.unavailable {
            throw App_provided_data.errBGTaskSchedulerUnavailable()!
        } catch {
            throw MuunError(error)
        }
    }

    private func pendingRequest(_ taskType: BackgroundActionsTaskType) throws -> BGTaskRequest? {
        let requests: [BGTaskRequest]
        do {
            requests = try Single<[BGTaskRequest]>.create { single in
                self.taskScheduler.getPendingTaskRequests { requests in
                    single(.success(requests))
                }
                return Disposables.create()
            }
            .toBlocking(timeout: Constants.pendingRequestsTimeoutInSeconds)
            .single()
        } catch {
            throw MuunError(error)
        }

        return requests.first { $0.identifier == taskType.identifier }
    }

    /// Reports one run's start and end to analytics.
    private struct BackgroundActionsRunReport {
        let id = UUID().uuidString
        let startTime = clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW)
        let executionContext: BackgroundActionsExecutionContext

        init(executionContext: BackgroundActionsExecutionContext) {
            self.executionContext = executionContext
        }

        func reportStarted(_ bgRefreshStatus: UIBackgroundRefreshStatus) {
            report(.started(bgRefreshStatus: bgRefreshStatus))
        }

        func reportSuccess() {
            report(.success(durationMs: durationMs))
        }

        func reportFailure(_ error: Error) {
            logFailure(error)
            report(.failure(durationMs: durationMs, reason: failureReason(error)))
        }

        private func logFailure(_ error: Error) {
            // How a wake ends a run that outlasts it.
            if let interrupted =
                (error as? MuunError)?.kind as? BackgroundActionsRunInterruptedError {
                Logger.log(.info, "background actions run ended early: \(interrupted)")
                return
            }

            Logger.log(error: error)
        }

        private func failureReason(_ error: Error) -> BackgroundActionsRunEvent.FailureReason {
            switch (error as? MuunError)?.kind as? BackgroundActionsRunInterruptedError {
            case .timedOut:
                return .timeout
            case .cancelled:
                return .stopped
            case nil:
                let kind = (error as? MuunError)?.kind ?? error
                return .error(type: String(describing: type(of: kind)))
            }
        }

        private var durationMs: Int {
            return Int((clock_gettime_nsec_np(CLOCK_MONOTONIC_RAW) - startTime) / 1_000_000)
        }

        private func report(_ phase: BackgroundActionsRunEvent.Phase) {
            AnalyticsHelper.logEvent(BackgroundActionsRunEvent(
                runId: id,
                executionContext: executionContext,
                phase: phase
            ))
        }
    }
}
