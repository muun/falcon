//
//  SessionRepository.swift
//  falcon
//
//  Created by Juan Pablo Civile on 06/12/2018.
//  Copyright © 2018 muun. All rights reserved.
//

import Foundation
import RxSwift

class SessionRepository {

    enum Errors: Error, ClassifiedError {
        // Not a non-negative decimal number. Older versions stored negatives when they spent
        // an attempt on an unreadable counter. Nil when the bytes aren't UTF-8.
        case pinAttemptsLeftCorrupt(raw: String?)

        var classification: ErrorClassification {
            switch self {
            case .pinAttemptsLeftCorrupt:
                return .unexpected
            }
        }
    }

    private let preferences: Preferences
    private let secureStorage: SecureStorage
    private let walletService: WalletService
    private let secureKeyValueStoreRepository: SecureKeyValueStoreRepository

    init(
        preferences: Preferences,
        secureStorage: SecureStorage,
        walletService: WalletService,
        secureKeyValueStoreRepository: SecureKeyValueStoreRepository
    ) {
        self.preferences = preferences
        self.secureStorage = secureStorage
        self.walletService = walletService
        self.secureKeyValueStoreRepository = secureKeyValueStoreRepository
    }

    func setStatus(_ status: SessionStatus) {
        preferences.set(object: status, forKey: .sessionStatus)
    }

    func watchStatus() -> Observable<SessionStatus?> {
        return preferences.watchObject(key: .sessionStatus)
    }

    func getStatus() -> SessionStatus? {
        return preferences.object(forKey: .sessionStatus)
    }

    /// Emits whether the user is logged in and the one-time post-login (or wallet creation) sync
    /// has completed. Stays true until logout.
    func watchSyncCompleted() -> Observable<Bool> {
        return preferences.watchString(key: .syncStatus).map { $0 == "success" }
    }

    func store(pin: String) throws {
        // TODO: take the pin as bytes: the String it arrives as can't be wiped.
        var pinBytes = Data(pin.utf8)
        // The input copy is plaintext pin material too.
        defer { Secret.wipe(&pinBytes) }

        try secureKeyValueStoreRepository.put(key: SecureStorage.Keys.pin.rawValue, value: pinBytes)
    }

    /// Compares `pin` against the stored one without copying the stored bytes out of the
    /// secret scope. Throws when the stored pin can't be read, so a storage failure is never
    /// mistaken for a mismatch.
    func verifyPin(_ pin: String) throws -> Bool {
        // TODO: take the pin as bytes: the String it arrives as can't be wiped.
        var matches = false
        try secureKeyValueStoreRepository.get(key: SecureStorage.Keys.pin.rawValue).withSecret {
            matches = $0.elementsEqual(pin.utf8)
        }
        return matches
    }

    // TODO: still on SecureStorage.has, an open exception to securekv having no has(): checking
    // whether a lock is set must not decrypt the pin.
    func hasPin() throws -> Bool {
        return try self.secureStorage.has(.pin)
    }

    func store(pinAttemptsLeft: Int) throws {
        try secureKeyValueStoreRepository.put(
            key: SecureStorage.Keys.pinAttemptsLeft.rawValue,
            value: Data(String(pinAttemptsLeft).utf8)
        )
    }

    func getPinAttemptsLeft() throws -> Int {
        var raw: String?
        try secureKeyValueStoreRepository.get(key: SecureStorage.Keys.pinAttemptsLeft.rawValue)
            .withSecret {
                // The counter isn't secret material, so going through a String is fine here.
                raw = String(data: $0, encoding: .utf8)
            }

        guard let pinAttemptsLeft = raw.flatMap({ Int($0) }), pinAttemptsLeft >= 0 else {
            throw MuunError(Errors.pinAttemptsLeftCorrupt(raw: raw))
        }
        return pinAttemptsLeft
    }

    func store(pinLength: Int) {
        let int32PinLength = Int32(pinLength)
        walletService.saveInt32(
            key: Persistence.pinLength.rawValue,
            value: int32PinLength
        )
    }

    func getPinLength() -> Int {
        let legacyPinLength: Int32 = Int32(PinLength.legacy)
        let pinLength = walletService.getInt32(
            key: Persistence.pinLength.rawValue,
            defaultValue: legacyPinLength
        )
        return Int(pinLength)
    }

    func storeAuthToken(_ authToken: String) throws {
        try secureStorage.store(authToken, at: .authToken)
    }

    func getAuthToken() throws -> String {
        return try self.secureStorage.get(.authToken)
    }

    func hasAuthToken() throws -> Bool {
        return try self.secureStorage.has(.authToken)
    }

    func deleteAuthToken() {
        secureStorage.delete(.authToken)
    }

    func store(lastNotificationId: Int) {
        preferences.set(value: lastNotificationId, forKey: .lastNotificationId)
    }

    func getLastNotificationId() -> Int {
        return preferences.integer(forKey: .lastNotificationId)
    }

    func setBiometricIdStatus(_ status: Bool) {
        preferences.set(object: status, forKey: .isBiometricIdSet)
    }

    func getBiometricIdStatus() -> Bool? {
        return preferences.object(forKey: .isBiometricIdSet)
    }
}
