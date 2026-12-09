//
//  FCMTokenAction.swift
//  falcon
//
//  Created by Manu Herrera on 20/12/2018.
//  Copyright © 2018 muun. All rights reserved.
//

import Foundation
import RxSwift

public class FCMTokenAction: AsyncAction<()>, Runnable {

    private let houstonService: HoustonService
    private let preferences: Preferences
    private let sessionActions: SessionActions
    private let timer: MUTimer
    private let failureModeRetryInSeconds: TimeInterval = 30
    private let syncLock = NSLock()
    // Guarded by syncLock: AsyncAction marks loading too late to prevent overlapping runs,
    // and readers of earlier results can reset it.
    private var isSyncing = false

    public init(
        houstonService: HoustonService,
        preferences: Preferences,
        sessionActions: SessionActions,
        timer: MUTimer
    ) {
        self.houstonService = houstonService
        self.preferences = preferences
        self.sessionActions = sessionActions
        self.timer = timer

        super.init(name: "FCMTokenAction")
    }

    fileprivate func runAgainIfSyncedTokenIsNotTheLastOne(syncedToken: String) {
        // if a Token has been retrieved during paranoid mode and it is not synced, sync again.
        if let stringFromStorage = self.preferences.string(forKey: .gcmToken),
           stringFromStorage != syncedToken {
            // Don't store the token again: FCM may have already stored a newer one.
            self.run(token: stringFromStorage, tokenIsFromStorage: true)
        }
    }

    /**
     Runned from TaskRunner.
     */
    func run() {
        // This if is to avoid users who never has permissions or has the token synced from running
        // by mistake.
        if preferences.has(key: .gcmToken) && !preferences.bool(forKey: .gcmTokenSynced) {
            self.runOnFailureMode()
        }
    }

    /**
     Attempt to sync FCMToken with houston. If the token is not successfully synced it will
     enter in failure mode.
     Failure mode attempts to send the token again every 30 seconds.
     In case of killing the app with a syncing error the app will sync with the old fcm token
     when waking up. If a new fcm token arrives while we are already syncing, that token will
     be processed by runAgainIfSyncedTokenIsNotTheLastOne.
     */
    public func run(
        token: String,
        tokenIsFromStorage: Bool = false
    ) {
        // This must be run here because the implementation of runSingle() ignores calls if the 
        // asyncAction is already running. Otherwise, incoming tokens will be lost.

        // Prevent tokens coming from FCM to be overwritten by tokens from failure mode.
        // Tokens coming from FCM are fresh are FCM is the source of truth.
        if !tokenIsFromStorage {
            self.preferences.set(value: token, forKey: .gcmToken)
        }

        // Keep the callback's token pending for the current sync's re-check or a retry.
        if shouldAvoidADirectCallDueToFailureMode(tokenIsFromStorage) {
            return
        }

        // The active sync will re-check the stored token on success or schedule a retry on failure.
        guard tryStartSync() else {
            return
        }

        var syncedToken: String?
        let single = Single.deferred { () -> Single<()> in
            guard self.sessionActions.isLoggedIn() else {
                return Single.just(())
            }

            self.preferences.set(value: false, forKey: .gcmTokenSynced)
            syncedToken = token

            return self.houstonService.updateGcmToken(gcmToken: token)
        }.do(onSuccess: { completion in
            self.preferences.set(value: true, forKey: .gcmTokenSynced)
            self.stopFailureMode()
            self.endSyncOncePublished {
                // nil when this run sent nothing, like a logged out one.
                syncedToken.map {
                    self.runAgainIfSyncedTokenIsNotTheLastOne(syncedToken: $0)
                }
            }
        }, onError: { error in
            self.preferences.set(value: false, forKey: .gcmTokenSynced)
            self.enterFailureMode()
            self.endSyncOncePublished()
        })

        runSingle(single)
    }

    private func tryStartSync() -> Bool {
        return syncLock.withLock {
            if isSyncing {
                return false
            }
            isSyncing = true
            return true
        }
    }

    /// Releases the sync after result publication, so `next` can start a new run.
    /// Call from this sync's `do(onSuccess:onError:)`, before its result is published:
    /// earlier may observe the previous result; later may miss this one after a reader resets it.
    /// All runs must enter through `run(token:tokenIsFromStorage:)`; bypassing it can make
    /// `runSingle` ignore a guarded run, leaving `isSyncing` set forever.
    private func endSyncOncePublished(then next: @escaping () -> Void = {}) {
        _ = getValue().subscribe(onSuccess: { _ in
            self.syncLock.withLock { self.isSyncing = false }
            next()
        }, onError: { _ in
            self.syncLock.withLock { self.isSyncing = false }
        })
    }

    @objc private func runOnFailureMode() {
        if let token = preferences.string(forKey: .gcmToken) {
            run(token: token, tokenIsFromStorage: true)
        } else {
            Logger.log(.err, "TokenSyncing in failure mode but there is no token in preferences")
        }
    }

    private func stopFailureMode() {
        self.timer.stop()
    }

    private func enterFailureMode() {
        timer.stop()
        timer.start(
            timeInterval: failureModeRetryInSeconds,
            target: self,
            selector: #selector(self.runOnFailureMode),
            repeats: true
        )
    }

    private func shouldAvoidADirectCallDueToFailureMode(_ tokenIsFromStorage: Bool) -> Bool {
        return !tokenIsFromStorage
        && preferences.has(key: .gcmTokenSynced) // On the first run ever the value is not there.
        && !preferences.bool(forKey: .gcmTokenSynced)
    }
}
