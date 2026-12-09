//
//  ApplicationLockManager.swift
//  falcon
//
//  Created by Manu Herrera on 22/11/2018.
//  Copyright © 2018 muun. All rights reserved.
//

import Foundation

public class ApplicationLockManager {

    static let attempts = 3
    static let secondsInBackgroundBeforeShowingLockScreen = 10

    public enum PinCheck {
        case invalid(isUnrecoverableUser: Bool)
        case valid
        case noMoreAttempts
        // The pin or its attempts counter couldn't be read or updated, so there is no verdict
        // and no attempt is spent.
        case unreadable
    }

    enum Errors: Error, ClassifiedError {
        // Reported apart from pin failures: securekv raises the same errors for both. securekv
        // already reports the underlying failure, so callers only leave a breadcrumb.
        case attemptsLeftUnavailable(cause: Error)

        var classification: ErrorClassification {
            switch self {
            case .attemptsLeftUnavailable:
                return .unexpected
            }
        }
    }

    private let secureStorage: SecureStorage
    private let sessionRepository: SessionRepository
    private let logoutAction: LogoutAction
    private let userRepository: UserRepository
    private let preferences: Preferences

    init(
        secureStorage: SecureStorage,
        sessionRepository: SessionRepository,
        logoutAction: LogoutAction,
        userRepository: UserRepository,
        preferences: Preferences
    ) {

        self.secureStorage = secureStorage
        self.sessionRepository = sessionRepository
        self.logoutAction = logoutAction
        self.userRepository = userRepository
        self.preferences = preferences
    }

    public var isShowingLockScreen: Bool = false
    var lastTimeActive: Double = 0

    public func firstLaunch() {
        // Secure storage isn't cleared when the app is uninstalled
        secureStorage.wipeAll()
        // Preferences aren't cleared when someone transfer their data onto a new iOS device
        preferences.wipeAll()
        // Create the data dir for libwallet
        LibwalletStorageHelper.ensureExists()
    }

    public func wipeDataAndLogOut() {
        logoutAction.run()
    }

    private func getSecondsInBackground() -> Int {
        return Int(Date().timeIntervalSince1970 - lastTimeActive)
    }

    public func shouldShowLockScreen() -> Bool {
        var hasPin: Bool = false

        do {
            hasPin = try sessionRepository.hasPin()
        } catch {
            Logger.fatal(error: error)
        }

        let inactivityThreshold = ApplicationLockManager
            .secondsInBackgroundBeforeShowingLockScreen
        let showPinDueToInactivty = appWasTerminated()
            || getSecondsInBackground() > inactivityThreshold

        return hasPin
            && showPinDueToInactivty
            && !isShowingLockScreen
    }

    public func isValid(pin: String) -> PinCheck {
        if userRepository.isUnrecoverableUser() {
            return isValidForUnrecoverableUser(pin: pin)
        }

        return isValidForUser(pin: pin)
    }

    public func resetNumberOfAttemptsAfterValidAuthMethod() throws {
        try storeAttemptsLeft(ApplicationLockManager.attempts)
    }

    private func isValidForUser(pin: String) -> PinCheck {
        do {
            // Read before the pin, so no verdict is given without a counter to charge it to.
            let attemptsLeft = try fetchAttemptsLeft()
            if attemptsLeft == 0 {
                // Stored right before the logout of the last failure: that logout didn't finish.
                Logger.log(.err, "Pin attempts counter is 0: re-running an unfinished logout")
                wipeDataAndLogOut()
                return .noMoreAttempts
            }

            if try sessionRepository.verifyPin(pin) {
                try resetNumberOfAttemptsAfterValidAuthMethod()
                return .valid
            }

            if attemptsLeft == 1 {
                // Best effort: the logout below goes ahead even if this write fails.
                do {
                    try storeAttemptsLeft(0)
                } catch {
                    Logger.log(.err, "Couldn't store the exhausted pin attempts counter")
                }

                wipeDataAndLogOut()
                return .noMoreAttempts
            }

            try storeAttemptsLeft(attemptsLeft - 1)
            return .invalid(isUnrecoverableUser: false)

        } catch {
            return unreadable(error)
        }
    }

    /*
     Anon users can input their pin infinite times wrong, since
     we can't log out them because they would lose their funds.
     */
    private func isValidForUnrecoverableUser(pin: String) -> PinCheck {
        do {
            let isValid = try sessionRepository.verifyPin(pin)

            if isValid {
                return .valid
            } else {
                return .invalid(isUnrecoverableUser: true)
            }
        } catch {
            return unreadable(error)
        }
    }

    private func unreadable(_ error: Error) -> PinCheck {
        let kind = (error as? MuunError)?.kind
        if kind is Errors {
            // Without the counter read or updated there is no verdict, whichever way the pin went.
            Logger.log(.err, "Pin attempts counter unavailable: no verdict")
        } else if kind as? SecureKeyValueStoreError == .notFound {
            // A missing pin means the record vanished between hasPin() saying true and this read.
            // hasPin() answers false from here on, so the next cold start goes to the pin setup;
            // until then the lock stays up. Of the securekv failures, log only NotFound: the store
            // treats it as expected and doesn't log it, while it already reported any other one.
            Logger.log(error: error)
        }
        return .unreadable
    }

    /// Nil when the counter can't be read, so callers show no hint instead of a made-up one.
    public func attemptsLeft() -> Int? {
        do {
            return try fetchAttemptsLeft()
        } catch {
            Logger.log(.err, "Pin attempts counter unavailable")
            return nil
        }
    }

    /// Reads the counter, reseeding it to the maximum when it's missing or corrupt. Any other
    /// failure, including a failed reseed, surfaces as `attemptsLeftUnavailable`.
    func fetchAttemptsLeft() throws -> Int {
        let attemptsLeft: Int
        do {
            attemptsLeft = try sessionRepository.getPinAttemptsLeft()
        } catch let error as MuunError
            where error.kind as? SecureKeyValueStoreError == .notFound {
            // Expected after wipe(preservePin:), which keeps the pin and drops the counter.
            Logger.log(.info, "Reseeding a missing pin attempts counter")
            return try reseedAttemptsLeft()
        } catch let error as MuunError where error.kind is SessionRepository.Errors {
            Logger.log(error: error)
            return try reseedAttemptsLeft()
        } catch {
            throw MuunError(Errors.attemptsLeftUnavailable(cause: error))
        }

        return attemptsLeft
    }

    private func reseedAttemptsLeft() throws -> Int {
        try storeAttemptsLeft(ApplicationLockManager.attempts)
        return ApplicationLockManager.attempts
    }

    private func storeAttemptsLeft(_ attemptsLeft: Int) throws {
        do {
            try sessionRepository.store(pinAttemptsLeft: attemptsLeft)
        } catch {
            throw MuunError(Errors.attemptsLeftUnavailable(cause: error))
        }
    }

    public func recoverableUserHasAttemptsAlreadySpent() -> Bool {
        // Checked first: reading the counter can reseed it, and unrecoverable users don't use it.
        guard !userRepository.isUnrecoverableUser(), let attemptsLeft = attemptsLeft() else {
            return false
        }

        return attemptsLeft < ApplicationLockManager.attempts
    }

    public func getBiometricIdStatus() -> Bool? {
        return sessionRepository.getBiometricIdStatus()
    }

    public func setBiometricIdStatus(_ status: Bool) {
        return sessionRepository.setBiometricIdStatus(status)
    }

    public func set(pin: String) {
        // Saved first, so the keypad matches the chosen pin even if a store below throws.
        sessionRepository.store(pinLength: pin.count)

        do {
            try sessionRepository.store(pin: pin)
            try storeAttemptsLeft(ApplicationLockManager.attempts)
        } catch {
            Logger.log(.err, "Couldn't store the pin or its attempts counter")
        }
    }

    public func getPinLength() -> Int {
        return sessionRepository.getPinLength()
    }

    public func appWillResignActive() {
        lastTimeActive = Date().timeIntervalSince1970
    }

    public func shouldStartSetUpPinFlow() -> Bool {
        // This should only happens if the user is logged in and doesnt have a pin code
        let isLoggedIn = userRepository.getUser() != nil
        var hasPin: Bool = false
        do {
            hasPin = try sessionRepository.hasPin()
        } catch {
            Logger.fatal(error: error)
        }

        return isLoggedIn
            && !hasPin
            && !isShowingLockScreen
    }

    private func appWasTerminated() -> Bool {
        // If the app is terminated, then Application Lock Manager will be instantiated once the app
        // is reopen
        // causing lastTimeActive variable to be 0
        return lastTimeActive == 0
    }

}
