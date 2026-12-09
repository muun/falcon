//
//  BackgroundActionsTest.swift
//  falconTests
//
//  Created by Tobias Brandy on 06/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import BackgroundTasks
import XCTest
import Libwallet

@testable import Muun

/// Runs the scheduler against the real libwallet, faking only iOS and the periodic actions. Every
/// run with a wallet registers libwallet's static functions, so it runs the periodic actions and
/// asks for the next wakes.
class BackgroundActionsTest: MuunTestCase {

    private let refreshId = BackgroundActionsTaskType.refresh.identifier
    private let processingId = BackgroundActionsTaskType.processing.identifier
    private let periodicActionCalls: Set = [
        "pullNotifications",
        "syncRealTimeData",
        "registerInvoices",
        "syncExternalAddressIndexes"
    ]

    private var walletService: WalletService!
    private var taskScheduler: FakeBGTaskSchedulerAdapter!
    private var session: FakeSessionProvider!
    private var periodicActions: FakePeriodicActionsBridge!
    private var preferences: Preferences!
    private var scheduler: BackgroundActionsScheduler!
    private var runner: BackgroundActionsForegroundRunner!

    override func setUp() {
        walletService = WalletService()
        taskScheduler = FakeBGTaskSchedulerAdapter()
        session = FakeSessionProvider()
        periodicActions = FakePeriodicActionsBridge()
        preferences = Preferences(
            userDefaults: UserDefaults(suiteName: "muun_background_actions_tests")!
        )
        preferences.remove(key: .syncStatus)
        scheduler = BackgroundActionsScheduler(
            walletService: walletService,
            taskScheduler: taskScheduler,
            application: FakeUIApplicationAdapter()
        )
        runner = BackgroundActionsForegroundRunner(
            scheduler: scheduler,
            sessionRepository: SessionRepository(
                preferences: preferences,
                secureStorage: SecureStorage(keychainRepository: keychainRepository),
                walletService: walletService,
                secureKeyValueStoreRepository: SecureKeyValueStoreRepository(
                    store: SecureKeyValueStore(keychainRepository: keychainRepository)
                )
            )
        )

        scheduler.registerLaunchHandlers()

        // Last, since MuunTestCase.setUp() calls configureLibwallet, which needs the scheduler.
        super.setUp()
    }

    override func tearDown() {
        runner.onEnterBackground()

        super.tearDown()
    }

    override func configureLibwallet(_ config: App_provided_dataConfig) {
        config.iosBackgroundActionsBridge = scheduler
        config.sessionProvider = session
        config.periodicActionsBridge = periodicActions
    }

    func testInfoPlistPermitsBothTasks() {
        let identifiers = Bundle.main.object(
            forInfoDictionaryKey: "BGTaskSchedulerPermittedIdentifiers"
        ) as? [String]
        let modes = Bundle.main.object(forInfoDictionaryKey: "UIBackgroundModes") as? [String]

        XCTAssertEqual(Set(identifiers ?? []), [refreshId, processingId])
        XCTAssertTrue(Set(modes ?? []).isSuperset(of: ["fetch", "processing"]))
    }

    func testForegroundRun() {
        expectForegroundRunToEnd()

        completeSync()
        runner.onEnterForeground()
        waitForExpectations(timeout: 10)

        XCTAssertEqual(Set(periodicActions.calls), periodicActionCalls)
        // Asked at the start of the run, and kept at its end.
        XCTAssertEqual(taskScheduler.submitted.map(\.identifier), [refreshId, processingId])
        XCTAssertTrue(taskScheduler.submitted.allSatisfy { $0.earliestBeginDate == nil })
        XCTAssertTrue(taskScheduler.cancelled.isEmpty)
    }

    func testForegroundRunAfterLoggingIn() {
        runner.onEnterForeground()

        XCTAssertTrue(periodicActions.calls.isEmpty)

        expectForegroundRunToEnd()
        completeSync()
        waitForExpectations(timeout: 10)

        XCTAssertEqual(Set(periodicActions.calls), periodicActionCalls)
        XCTAssertEqual(taskScheduler.submitted.map(\.identifier), [refreshId, processingId])
    }

    func testForegroundRunSucceedsWhenTheBGTaskSchedulerIsUnavailable() {
        taskScheduler.submitError = BGTaskScheduler.Error(.unavailable)

        let call = walletService.runDueBackgroundActions(.foreground, timeoutInSeconds: 10)

        XCTAssertNoThrow(try call.response.wait())
        XCTAssertEqual(Set(periodicActions.calls), periodicActionCalls)
    }

    func testRefreshLaunch() {
        let task = launch(.refresh)

        XCTAssertEqual(task.completions, [true])
        XCTAssertEqual(Set(periodicActions.calls), periodicActionCalls)
        // The launch resubmits its request undated, and the run's end dates it.
        XCTAssertEqual(taskScheduler.submitted.map(\.identifier), [refreshId, refreshId])
        XCTAssertNil(taskScheduler.submitted.first?.earliestBeginDate)
        XCTAssertNotNil(taskScheduler.submitted.last?.earliestBeginDate)
        XCTAssertTrue(taskScheduler.cancelled.isEmpty)
    }

    func testProcessingLaunch() {
        let task = launch(.processing)

        XCTAssertEqual(task.completions, [true])
        XCTAssertEqual(Set(periodicActions.calls), periodicActionCalls)
        XCTAssertEqual(taskScheduler.submitted.map(\.identifier), [processingId, processingId])
        XCTAssertNil(taskScheduler.submitted.first?.earliestBeginDate)
        XCTAssertNotNil(taskScheduler.submitted.last?.earliestBeginDate)
        XCTAssertTrue(taskScheduler.cancelled.isEmpty)
    }

    func testLaunchWithoutWallet() {
        session.loggedIn = false

        let task = launch(.refresh)

        XCTAssertEqual(task.completions, [true])
        XCTAssertTrue(periodicActions.calls.isEmpty)
        XCTAssertEqual(taskScheduler.cancelled, [refreshId, processingId])
    }

    func testResetData() throws {
        try walletService.resetData()

        XCTAssertEqual(taskScheduler.cancelled, [refreshId, processingId])
    }

    func testCancelledRun() throws {
        // Holds the run at its first pending requests read, so it can't end before the call is
        // cancelled.
        let hold = DispatchGroup()
        hold.enter()
        taskScheduler.pendingRequestsHold = hold

        let started = expectation(description: "run started")
        started.assertForOverFulfill = false
        taskScheduler.pendingRequestsExpectation = started

        let call = walletService.runDueBackgroundActions(.foreground, timeoutInSeconds: 30)
        wait(for: [started], timeout: 10)
        call.cancel()

        assertFails(call, with: .cancelled)

        hold.leave()

        // Waits behind the cancelled run on libwallet's run lock, so it ends before the next test.
        try walletService.runDueBackgroundActions(.foreground, timeoutInSeconds: 10).response.wait()
    }

    func testTimedOutRun() {
        let call = walletService.runDueBackgroundActions(.foreground, timeoutInSeconds: 0)

        assertFails(call, with: .timedOut)
    }

    private func launch(_ taskType: BackgroundActionsTaskType) -> FakeBGTaskAdapter {
        let task = FakeBGTaskAdapter()
        task.completedExpectation = expectation(description: "task completed")

        taskScheduler.launch(taskType.identifier, task)
        waitForExpectations(timeout: 10)

        return task
    }

    /// A foreground run asks for both requests at its start and again at its end, and each ask
    /// reads the pending requests.
    private func expectForegroundRunToEnd() {
        let ended = expectation(description: "foreground run ended")
        ended.expectedFulfillmentCount = 4
        taskScheduler.pendingRequestsExpectation = ended
    }

    private func completeSync() {
        preferences.set(value: "success", forKey: .syncStatus)
    }

    private func assertFails(
        _ call: WalletService.RunDueBackgroundActionsCall,
        with expected: BackgroundActionsRunInterruptedError,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertThrowsError(try call.response.wait(), file: file, line: line) { error in
            XCTAssertTrue(error.contains(expected), "\(error)", file: file, line: line)
        }
    }
}
