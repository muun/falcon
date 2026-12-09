//
//  BackgroundActionsForegroundRunnerTest.swift
//  falconTests
//
//  Created by Tobias Brandy on 15/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import XCTest

@testable import Muun

class BackgroundActionsForegroundRunnerTest: MuunTestCase {

    private var walletService: FakeWalletService!
    private var preferences: Preferences!
    private var runner: BackgroundActionsForegroundRunner!

    override func setUp() {
        super.setUp()

        walletService = FakeWalletService()
        preferences = resolve()
        runner = BackgroundActionsForegroundRunner(
            scheduler: BackgroundActionsScheduler(
                walletService: walletService,
                taskScheduler: FakeBGTaskSchedulerAdapter(),
                application: FakeUIApplicationAdapter()
            ),
            sessionRepository: resolve()
        )
    }

    override func tearDown() {
        runner.onEnterBackground()

        super.tearDown()
    }

    func testForegroundWaitsForTheSync() {
        runner.onEnterForeground()

        XCTAssertTrue(walletService.runs.isEmpty)

        completeSync()

        XCTAssertEqual(walletService.runs.count, 1)
    }

    func testForegroundRunsAgainAfterLoggingInAgain() throws {
        completeSync()
        runner.onEnterForeground()
        try XCTUnwrap(walletService.runs.first).promise.succeed(())

        completeSync()

        XCTAssertEqual(walletService.runs.count, 1)

        preferences.wipeAll()
        completeSync()

        XCTAssertEqual(walletService.runs.count, 2)
    }

    func testBackgroundStopsWaitingForTheSync() {
        runner.onEnterForeground()
        runner.onEnterBackground()

        completeSync()

        XCTAssertTrue(walletService.runs.isEmpty)
    }

    func testForegroundWithinTheCooldownDoesNotRun() throws {
        completeSync()
        runner.onEnterForeground()
        try XCTUnwrap(walletService.runs.first).promise.succeed(())

        runner.onEnterBackground()
        runner.onEnterForeground()

        XCTAssertEqual(walletService.runs.count, 1)
    }

    func testLoggingOutClearsTheCooldown() throws {
        completeSync()
        runner.onEnterForeground()
        try XCTUnwrap(walletService.runs.first).promise.succeed(())

        runner.onEnterBackground()
        preferences.wipeAll()
        runner.onEnterForeground()
        completeSync()

        XCTAssertEqual(walletService.runs.count, 2)
    }

    private func completeSync() {
        preferences.set(value: "success", forKey: .syncStatus)
    }
}
