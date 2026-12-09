//
//  FCMTokenActionTest.swift
//  falconTests
//
//  Created by Lucas Serruya on 22/05/2024.
//  Copyright © 2024 muun. All rights reserved.
//

import XCTest
@testable import Muun

class FCMTokenActionTest: MuunTestCase {
    private let fakeToken = "fakeToken"
    private let secondFakeToken = "secondFakeToken"
    private let thirdFakeToken = "thirdFakeToken"

    var timer: MUTimerFake!
    var houstonService: FakeHoustonService!
    var subject: FCMTokenAction!
    var sessionRepository: SessionRepository!
    var preferences: Preferences!

    override func setUp() {
        super.setUp()
        preferences = resolve()
        houstonService = replace(.singleton, HoustonService.self, FakeHoustonService.init)
        timer = replace(.singleton, MUTimer.self, MUTimerFake.init)
        sessionRepository = resolve()

        // This expectation is surviving among tests causing problems.
        houstonService.updateGcmTokenExpectation = nil
        
        subject = resolve()
    }
    
    override func tearDown() {
        super.tearDown()

        // Expectations must only live in the scope of one test only
        self.houstonService.updateGcmTokenExpectation = nil
    }


    func test_runLoggedOut() {
        sessionRepository.setStatus(.CREATED)
        
        subject.run(token: fakeToken)
        
        XCTAssertEqual(preferences.string(forKey: .gcmToken), fakeToken)
        XCTAssertEqual(houstonService.updateGcmTokenCalledCount, 0)
    }

    func test_runSuccessfully() {
        sessionRepository.setStatus(.LOGGED_IN)
        houstonService.canUpdateGcmToken = true

        subject.run(token: fakeToken)

        XCTAssertEqual(preferences.string(forKey: .gcmToken), fakeToken)
        XCTAssertEqual(houstonService.updateGcmTokenCalledCount, 1)
        XCTAssertEqual(timer.stopCalledCount, 1)
        XCTAssertTrue(self.preferences.bool(forKey: .gcmTokenSynced))
    }

    func test_enterFailureModeOnUpdateFailed() {
        sessionRepository.setStatus(.LOGGED_IN)
        houstonService.canUpdateGcmToken = false

        subject.run(token: fakeToken)

        XCTAssertEqual(preferences.string(forKey: .gcmToken), fakeToken)
        XCTAssertEqual(houstonService.updateGcmTokenCalledCount, 1)
        XCTAssertEqual(timer.stopCalledCount, 1)
        XCTAssertEqual(timer.startCalledCount, 1)
        XCTAssertFalse(self.preferences.bool(forKey: .gcmTokenSynced))
    }

    func test_storeFcmTokenWithoutSyncingWhileInFailureMode() {
        sessionRepository.setStatus(.LOGGED_IN)
        // A previous sync failed.
        preferences.set(value: false, forKey: .gcmTokenSynced)

        subject.run(token: fakeToken)

        XCTAssertEqual(preferences.string(forKey: .gcmToken), fakeToken)
        XCTAssertEqual(houstonService.updateGcmTokenCalledCount, 0)
        XCTAssertEqual(timer.stopCalledCount, 0)
        XCTAssertFalse(self.preferences.bool(forKey: .gcmTokenSynced))
    }

    func test_syncOnStartupAfterFcmCallbackWhileInFailureMode() {
        sessionRepository.setStatus(.LOGGED_IN)
        // A previous sync failed, and the FCM callback runs before the TaskRunner.
        preferences.set(value: false, forKey: .gcmTokenSynced)
        subject.run(token: fakeToken)

        subject.run()

        XCTAssertEqual(houstonService.updateGcmTokenCalledCount, 1)
        XCTAssertEqual(houstonService.lastSyncedGCMToken, fakeToken)
        XCTAssertTrue(self.preferences.bool(forKey: .gcmTokenSynced))
    }

    func test_syncAgainOnNewTokenReceivedWhileSyncing() {
        houstonService.updateGcmTokenExpectation = expectation(description: "Wait for houston to be called twice")
        houstonService.updateGcmTokenExpectation?.expectedFulfillmentCount = 2

        sessionRepository.setStatus(.LOGGED_IN)
        //prevent houston from responding on time
        houstonService.shouldRespondToUpdateGcmToken.onNext(false)

        // we are syncing so next call will be ignored
        subject.run(token: fakeToken)
        // Ignored call
        subject.run(token: secondFakeToken)
        // Trigger the logic to detect last token has not been synced.
        houstonService.shouldRespondToUpdateGcmToken.onNext(true)

        waitForExpectations(timeout: 3.0) { _ in
            XCTAssertEqual(self.preferences.string(forKey: .gcmToken), self.secondFakeToken)
            XCTAssertEqual(self.houstonService.updateGcmTokenCalledCount, 2)
            XCTAssertEqual(self.timer.stopCalledCount, 2)
            XCTAssertEqual(self.houstonService.lastSyncedGCMToken, self.secondFakeToken)
            XCTAssertTrue(self.preferences.bool(forKey: .gcmTokenSynced))
        }
    }

    func test_tokensFromFcmHavePriorityOverEncoledParanoidModeTokens() {
        houstonService.updateGcmTokenExpectation = expectation(description: "Wait for houston to be called twice")
        houstonService.updateGcmTokenExpectation?.expectedFulfillmentCount = 2

        sessionRepository.setStatus(.LOGGED_IN)
        //prevent houston from responding on time
        houstonService.shouldRespondToUpdateGcmToken.onNext(false)

        // we are syncing so next call will be ignored
        subject.run(token: fakeToken, tokenIsFromStorage: false)
        // Ignored call
        subject.run(token: secondFakeToken, tokenIsFromStorage: false)
        // Ignored call
        subject.run(token: fakeToken, tokenIsFromStorage: true)
        // Trigger the logic to detect last token has not been synced.
        houstonService.shouldRespondToUpdateGcmToken.onNext(true)

        waitForExpectations(timeout: 3.0) { _ in
            XCTAssertEqual(self.preferences.string(forKey: .gcmToken), self.secondFakeToken)
            XCTAssertEqual(self.houstonService.updateGcmTokenCalledCount, 2)
            XCTAssertEqual(self.timer.stopCalledCount, 2)
            XCTAssertEqual(self.houstonService.lastSyncedGCMToken, self.secondFakeToken)
            XCTAssertTrue(self.preferences.bool(forKey: .gcmTokenSynced))
        }
    }

    func test_syncTokenStoredWhileSyncingWhenTheActionIsSlowToStopLoading() {
        sessionRepository.setStatus(.LOGGED_IN)
        keepTheActionLoadingAfterTheNextSync()

        houstonService.shouldRespondToUpdateGcmToken.onNext(false)
        subject.run(token: fakeToken)
        subject.run(token: secondFakeToken)
        houstonService.shouldRespondToUpdateGcmToken.onNext(true)

        waitForHoustonToSync(secondFakeToken)
        XCTAssertEqual(houstonService.lastSyncedGCMToken, secondFakeToken)
        XCTAssertTrue(preferences.bool(forKey: .gcmTokenSynced))
    }

    func test_syncTokenStoredAfterHoustonAnswersWhenTheActionIsSlowToStopLoading() {
        sessionRepository.setStatus(.LOGGED_IN)
        keepTheActionLoadingAfterTheNextSync()

        // houston answers right away, so the second token arrives while the action is loading.
        subject.run(token: fakeToken)
        subject.run(token: secondFakeToken)

        waitForHoustonToSync(secondFakeToken)
        XCTAssertEqual(houstonService.lastSyncedGCMToken, secondFakeToken)
        XCTAssertTrue(preferences.bool(forKey: .gcmTokenSynced))
    }

    func test_keepTokenDeliveredWhileTheStoredOneIsReChecked() {
        sessionRepository.setStatus(.LOGGED_IN)
        let deliveringPreferences = PreferencesDeliveringATokenOnRead(userDefaults: userDefaults)
        subject = FCMTokenAction(
            houstonService: houstonService,
            preferences: deliveringPreferences,
            sessionActions: resolve(),
            timer: timer
        )

        houstonService.shouldRespondToUpdateGcmToken.onNext(false)
        subject.run(token: fakeToken)
        subject.run(token: secondFakeToken)
        // FCM delivers a third token right after the re-check reads the second one.
        deliveringPreferences.tokenToDeliverOnNextRead = thirdFakeToken
        houstonService.shouldRespondToUpdateGcmToken.onNext(true)

        waitForHoustonToSync(thirdFakeToken)
        XCTAssertEqual(preferences.string(forKey: .gcmToken), thirdFakeToken)
    }

    func test_skipFailureModeRetryWhileSyncingEvenIfTheActionStopsLoading() {
        sessionRepository.setStatus(.LOGGED_IN)
        houstonService.shouldRespondToUpdateGcmToken.onNext(false)
        subject.run(token: fakeToken)
        // Simulate a late reset from a reader of the previous sync's result.
        subject.reset()

        subject.run()
        houstonService.shouldRespondToUpdateGcmToken.onNext(true)

        XCTAssertEqual(houstonService.updateGcmTokenCalledCount, 1)
    }

    func test_retryOnTimerTicOnceAFailedSyncEnds() {
        sessionRepository.setStatus(.LOGGED_IN)
        houstonService.canUpdateGcmToken = false
        subject.run(token: fakeToken)
        houstonService.canUpdateGcmToken = true

        retryUntilHoustonIsCalled(times: 2) { self.timer.tic() }

        XCTAssertEqual(houstonService.lastSyncedGCMToken, fakeToken)
        XCTAssertEqual(timer.stopCalledCount, 2)
        XCTAssertTrue(preferences.bool(forKey: .gcmTokenSynced))
    }

    func test_syncOnceLoggedInAfterALoggedOutRunEnds() {
        sessionRepository.setStatus(.CREATED)
        subject.run(token: fakeToken)
        sessionRepository.setStatus(.LOGGED_IN)

        retryUntilHoustonIsCalled(times: 1) { self.subject.run(token: self.fakeToken) }

        XCTAssertEqual(houstonService.lastSyncedGCMToken, fakeToken)
    }

    // This is actually executed by the taskRunner.
    func test_runOnStartup() {
        houstonService.updateGcmTokenExpectation = expectation(description: "Wait for houston to be called twice")

        sessionRepository.setStatus(.LOGGED_IN)
        preferences.set(value: secondFakeToken, forKey: .gcmToken)

        subject.run()

        waitForExpectations(timeout: 3.0) { _ in
            XCTAssertEqual(self.preferences.string(forKey: .gcmToken), self.secondFakeToken)
            XCTAssertEqual(self.houstonService.updateGcmTokenCalledCount, 1)
            XCTAssertEqual(self.timer.stopCalledCount, 1)
            XCTAssertEqual(self.houstonService.lastSyncedGCMToken, self.secondFakeToken)
            XCTAssertTrue(self.preferences.bool(forKey: .gcmTokenSynced))
        }
    }

    private enum Constants {
        // Exceeds the old 0.5s delay to reliably reproduce the race.
        static let busyStateQueueSeconds: TimeInterval = 0.6
    }

    /// Blocks the state queue after a first sync to delay publication of the next sync's result.
    private func keepTheActionLoadingAfterTheNextSync() {
        let queueIsBusy = expectation(description: "State queue busy")
        var blocked = false
        let subscription = subject.getState().subscribe(onNext: { state in
            guard state.type == .VALUE, !blocked else {
                return
            }
            blocked = true
            queueIsBusy.fulfill()
            Thread.sleep(forTimeInterval: Constants.busyStateQueueSeconds)
        })
        addTeardownBlock { subscription.dispose() }

        subject.run(token: fakeToken)
        wait(for: [queueIsBusy], timeout: 10.0)
    }

    private func waitForHoustonToSync(_ token: String) {
        let synced = NSPredicate { _, _ in self.houstonService.lastSyncedGCMToken == token }
        wait(for: [expectation(for: synced, evaluatedWith: nil)], timeout: 10.0)
    }

    /// Retries until Houston's total call count reaches `times`, allowing for skipped busy runs.
    private func retryUntilHoustonIsCalled(times: Int, retry: @escaping () -> Void) {
        let called = NSPredicate { _, _ in
            retry()
            return self.houstonService.updateGcmTokenCalledCount == times
        }
        wait(for: [expectation(for: called, evaluatedWith: nil)], timeout: 10.0)
    }

    /// Simulates FCM storing a newer token between the re-check's read and send.
    private final class PreferencesDeliveringATokenOnRead: Preferences {
        var tokenToDeliverOnNextRead: String?

        override func string(forKey: Persistence) -> String? {
            let stored = super.string(forKey: forKey)
            if forKey == .gcmToken, let token = tokenToDeliverOnNextRead {
                tokenToDeliverOnNextRead = nil
                set(value: token, forKey: .gcmToken)
            }
            return stored
        }
    }
}
