//
//  BackgroundActionsSchedulerTest.swift
//  falconTests
//
//  Created by Tobias Brandy on 06/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import BackgroundTasks
import GRPC
import Libwallet
import NIO
import XCTest

@testable import Muun

class BackgroundActionsSchedulerTest: MuunTestCase {

    private let refreshId = BackgroundActionsTaskType.refresh.identifier
    private let processingId = BackgroundActionsTaskType.processing.identifier

    private var walletService: FakeWalletService!
    private var taskScheduler: FakeBGTaskSchedulerAdapter!
    private var application: FakeUIApplicationAdapter!
    private var scheduler: BackgroundActionsScheduler!

    override func setUp() {
        super.setUp()

        walletService = FakeWalletService()
        taskScheduler = FakeBGTaskSchedulerAdapter()
        application = FakeUIApplicationAdapter()
        scheduler = BackgroundActionsScheduler(
            walletService: walletService,
            taskScheduler: taskScheduler,
            application: application
        )

        scheduler.registerLaunchHandlers()
    }

    // MARK: - Wakes

    func testScheduleWakeSubmitsWhenNothingIsPending() throws {
        try scheduler.scheduleRefreshWake(0)
        try scheduler.scheduleProcessingWake(milliseconds(minutes: 60))

        XCTAssertEqual(taskScheduler.submitted.count, 2)

        let refresh = try XCTUnwrap(taskScheduler.submitted[0] as? BGAppRefreshTaskRequest)
        XCTAssertEqual(refresh.identifier, refreshId)
        XCTAssertNil(refresh.earliestBeginDate)

        let processing = try XCTUnwrap(taskScheduler.submitted[1] as? BGProcessingTaskRequest)
        XCTAssertEqual(processing.identifier, processingId)
        XCTAssertTrue(processing.requiresNetworkConnectivity)
        XCTAssertTrue(processing.requiresExternalPower)
        assertDate(processing.earliestBeginDate, isMinutesFromNow: 60)
    }

    func testScheduleWakeDatesAnUndatedRequest() throws {
        taskScheduler.pending = [BGAppRefreshTaskRequest(identifier: refreshId)]

        try scheduler.scheduleRefreshWake(milliseconds(minutes: 15))

        XCTAssertEqual(taskScheduler.submitted.count, 1)
        assertDate(taskScheduler.submitted[0].earliestBeginDate, isMinutesFromNow: 15)
    }

    func testScheduleWakeLeavesAnyOtherPendingRequest() throws {
        let cases: [(pendingDate: Date?, minDelayMillis: Int64)] = [
            (nil, 0),
            (Date(timeIntervalSinceNow: 600), 0),
            (Date(timeIntervalSinceNow: 600), milliseconds(minutes: 60)),
        ]

        for (pendingDate, minDelayMillis) in cases {
            let pending = BGAppRefreshTaskRequest(identifier: refreshId)
            pending.earliestBeginDate = pendingDate
            taskScheduler.pending = [pending]

            try scheduler.scheduleRefreshWake(minDelayMillis)
        }

        XCTAssertTrue(taskScheduler.submitted.isEmpty)
    }

    func testScheduleWakeOnlyLooksAtItsOwnRequest() throws {
        taskScheduler.pending = [BGProcessingTaskRequest(identifier: processingId)]

        try scheduler.scheduleRefreshWake(0)

        XCTAssertEqual(taskScheduler.submitted.map(\.identifier), [refreshId])
    }

    func testScheduleWakeThrowsWhenTheSubmitFails() {
        taskScheduler.submitError = BGTaskScheduler.Error(.tooManyPendingTaskRequests)

        XCTAssertThrowsError(try scheduler.scheduleProcessingWake(0)) { error in
            XCTAssertTrue(error is MuunError, "\(error)")
        }
    }

    func testScheduleWakeThrowsLibwalletsErrorWhenTheSchedulerIsUnavailable() {
        taskScheduler.submitError = BGTaskScheduler.Error(.unavailable)

        XCTAssertThrowsError(try scheduler.scheduleProcessingWake(0)) { error in
            XCTAssertTrue(error is Universeerror, "\(error)")
            XCTAssertEqual(
                error.localizedDescription,
                App_provided_data.errBGTaskSchedulerUnavailable()!.localizedDescription
            )
        }
    }

    func testScheduleWakeThrowsWhenThePendingRequestsNeverArrive() {
        taskScheduler.answersPendingRequests = false

        XCTAssertThrowsError(try scheduler.scheduleRefreshWake(0))
        XCTAssertTrue(taskScheduler.submitted.isEmpty)
    }

    // MARK: - Launches

    func testRegisterLaunchHandlersOnMain() {
        XCTAssertEqual(taskScheduler.registered.map(\.identifier), [refreshId, processingId])
        XCTAssertTrue(taskScheduler.registered.allSatisfy { $0.queue === DispatchQueue.main })
    }

    func testRefreshLaunchResubmitsItsRequestAndRuns() throws {
        let task = FakeBGTaskAdapter()

        taskScheduler.launch(refreshId, task)

        let resubmitted = try XCTUnwrap(taskScheduler.submitted.first as? BGAppRefreshTaskRequest)
        XCTAssertEqual(taskScheduler.submitted.count, 1)
        XCTAssertNil(resubmitted.earliestBeginDate)

        let run = try XCTUnwrap(walletService.runs.first)
        XCTAssertEqual(run.executionContext, .backgroundRefresh)
        XCTAssertEqual(run.timeoutInSeconds, 25)
        XCTAssertTrue(task.completions.isEmpty)

        run.promise.succeed(())

        XCTAssertEqual(task.completions, [true])
    }

    func testProcessingLaunchResubmitsItsRequestAndRuns() throws {
        let task = FakeBGTaskAdapter()

        taskScheduler.launch(processingId, task)

        let resubmitted = try XCTUnwrap(taskScheduler.submitted.first as? BGProcessingTaskRequest)
        XCTAssertEqual(taskScheduler.submitted.count, 1)
        XCTAssertNil(resubmitted.earliestBeginDate)

        let run = try XCTUnwrap(walletService.runs.first)
        XCTAssertEqual(run.executionContext, .backgroundProcessing)
        XCTAssertEqual(run.timeoutInSeconds, 295)

        run.promise.fail(GRPCStatus(code: .unavailable, message: nil))

        XCTAssertEqual(task.completions, [false])
    }

    func testLaunchExpirationCancelsTheRun() throws {
        let task = FakeBGTaskAdapter()
        taskScheduler.launch(refreshId, task)

        task.expire()

        XCTAssertEqual(task.completions, [false])

        let run = try XCTUnwrap(walletService.runs.first)
        run.promise.succeed(())

        XCTAssertEqual(task.completions, [false])
    }

    func testLaunchRunsWhenTheResubmitFails() {
        taskScheduler.submitError = BGTaskScheduler.Error(.unavailable)

        taskScheduler.launch(refreshId, FakeBGTaskAdapter())

        XCTAssertEqual(walletService.runs.count, 1)
    }

    // MARK: - Foreground

    func testRunNowUsesTheForegroundContext() throws {
        scheduler.runNow()

        let run = try XCTUnwrap(walletService.runs.first)
        XCTAssertEqual(run.executionContext, .foreground)
        XCTAssertEqual(run.timeoutInSeconds, 30)
        XCTAssertEqual(application.begun.map(\.name), ["background_actions"])
        XCTAssertTrue(application.ended.isEmpty)
    }

    func testRunNowEndsTheBackgroundTaskWhenTheRunSucceeds() throws {
        scheduler.runNow()

        let task = try XCTUnwrap(application.begun.first)
        let run = try XCTUnwrap(walletService.runs.first)
        run.promise.succeed(())

        XCTAssertEqual(application.ended, [task.identifier])
    }

    func testRunNowEndsTheBackgroundTaskWhenTheRunFails() throws {
        scheduler.runNow()

        let task = try XCTUnwrap(application.begun.first)
        let run = try XCTUnwrap(walletService.runs.first)
        run.promise.fail(GRPCStatus(code: .unavailable, message: nil))

        XCTAssertEqual(application.ended, [task.identifier])
    }

    func testRunNowExpirationCancelsTheRunAndEndsTheBackgroundTaskOnce() throws {
        scheduler.runNow()

        let task = try XCTUnwrap(application.begun.first)
        let run = try XCTUnwrap(walletService.runs.first)

        application.expire(task.identifier)
        run.promise.succeed(())

        XCTAssertThrowsError(try run.promise.futureResult.wait()) { error in
            XCTAssertTrue(
                error.contains(BackgroundActionsRunInterruptedError.cancelled),
                "\(error)"
            )
        }
        XCTAssertEqual(application.ended, [task.identifier])
    }

    // MARK: - Helpers

    private func milliseconds(minutes: Int64) -> Int64 {
        return minutes * 60 * 1000
    }

    private func assertDate(
        _ date: Date?,
        isMinutesFromNow minutes: Double,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        guard let date else {
            XCTFail("expected a date", file: file, line: line)
            return
        }

        let expected = Date(timeIntervalSinceNow: minutes * 60)
        XCTAssertEqual(
            date.timeIntervalSince1970,
            expected.timeIntervalSince1970,
            accuracy: 5,
            file: file,
            line: line
        )
    }
}
