//
//  ApplicationLockManagerTest.swift
//  falconTests
//

import XCTest
import Dip
@testable import Muun

class ApplicationLockManagerTest: MuunTestCase {

    private let pin = "123456"
    private let legacyPin = "1234"
    private let wrongPin = "654321"
    private let pinKey = SecureStorage.Keys.pin.rawValue
    private let attemptsKey = SecureStorage.Keys.pinAttemptsLeft.rawValue

    var keychain: FailingKeychainRepository!
    var logoutAction: FakeLogoutAction!
    var secureStorage: SecureStorage!
    var sessionRepository: SessionRepository!
    var subject: ApplicationLockManager!

    override func setUp() {
        super.setUp()

        // Installed before anything resolves the securekv singletons, so they pick it up.
        let prefix: String = try! containers.last!.resolve(
            tag: DependencyContainer.DataTags.secureStoragePrefix
        )
        keychain = replace(.singleton, KeychainRepository.self) {
            FailingKeychainRepository(keyPrefix: prefix, group: Identifiers.keychainAccessGroup)
        }

        logoutAction = replace(.singleton, LogoutAction.self) {
            FakeLogoutAction(
                houstonService: self.resolve(),
                secureStorage: self.resolve(),
                databaseCoordinator: self.resolve(),
                preferences: self.resolve(),
                exchangeRateWindowRepository: self.resolve()
            )
        }

        secureStorage = resolve()
        sessionRepository = resolve()

        // Built by hand: replace() registers the fake under a no-argument key, so the domain
        // container would still autowire its own LogoutAction.init into the singleton.
        subject = ApplicationLockManager(
            secureStorage: secureStorage,
            sessionRepository: sessionRepository,
            logoutAction: logoutAction,
            userRepository: resolve(),
            preferences: resolve()
        )
    }

    func test_setPin_isReadableByLegacyStorage() throws {
        subject.set(pin: pin)

        XCTAssertEqual(try secureStorage.get(.pin), pin)
    }

    func test_setPin_savesPinLengthWhenAStoreFails() throws {
        // libwallet's storage outlives each test, so start from a length other than the pin's.
        sessionRepository.store(pinLength: legacyPin.count)
        keychain.failingStoreKeys = [attemptsKey]

        subject.set(pin: pin)

        // The pin is stored, so the keypad has to match it.
        XCTAssertEqual(try secureStorage.get(.pin), pin)
        XCTAssertEqual(subject.getPinLength(), pin.count)

        sessionRepository.store(pinLength: legacyPin.count)
        keychain.failingStoreKeys = [pinKey]

        subject.set(pin: pin)

        XCTAssertEqual(subject.getPinLength(), pin.count)
    }

    func test_isValid_acceptsPinsWrittenByLegacyStorage() throws {
        try secureStorage.store(legacyPin, at: .pin)
        assertCheck(subject.isValid(pin: legacyPin), "valid")

        try secureStorage.store(pin, at: .pin)
        assertCheck(subject.isValid(pin: pin), "valid")
    }

    func test_isValid_rejectsWrongPins() throws {
        try secureStorage.store(legacyPin, at: .pin)

        assertCheck(subject.isValid(pin: "4321"), "invalid(isUnrecoverableUser: true)")
        assertCheck(subject.isValid(pin: "123"), "invalid(isUnrecoverableUser: true)")
        assertCheck(subject.isValid(pin: "12345"), "invalid(isUnrecoverableUser: true)")
    }

    func test_verifyPin_throwsNotFoundWithoutPin() {
        XCTAssertThrowsError(try sessionRepository.verifyPin(pin)) { error in
            XCTAssertEqual(
                (error as? MuunError)?.kind as? SecureKeyValueStoreError,
                .notFound
            )
        }
    }

    func test_isValid_unreadablePin_spendsNoAttempt() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("2", at: .pinAttemptsLeft)
        keychain.failingGetKeys = [pinKey]

        assertCheck(subject.isValid(pin: pin), "unreadable")
        assertCheck(subject.isValid(pin: wrongPin), "unreadable")
        XCTAssertEqual(try storedAttemptsLeft(), "2")
    }

    func test_isValid_missingPin_spendsNoAttempt() throws {
        setRecoverableUser()
        try secureStorage.store("2", at: .pinAttemptsLeft)

        assertCheck(subject.isValid(pin: pin), "unreadable")
        XCTAssertEqual(try storedAttemptsLeft(), "2")
    }

    func test_isValid_unreadablePinForUnrecoverableUser() throws {
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("2", at: .pinAttemptsLeft)
        keychain.failingGetKeys = [pinKey]

        assertCheck(subject.isValid(pin: pin), "unreadable")
        XCTAssertEqual(try storedAttemptsLeft(), "2")

        keychain.failingGetKeys = []
        secureStorage.delete(.pin)

        assertCheck(subject.isValid(pin: pin), "unreadable")
        XCTAssertEqual(try storedAttemptsLeft(), "2")
    }

    func test_attemptsLeft_areReadableByLegacyStorage() throws {
        setRecoverableUser()

        subject.set(pin: pin)
        XCTAssertEqual(try storedAttemptsLeft(), "3")

        _ = subject.isValid(pin: wrongPin)
        XCTAssertEqual(try storedAttemptsLeft(), "2")

        _ = subject.isValid(pin: pin)
        XCTAssertEqual(try storedAttemptsLeft(), "3")
    }

    func test_getPinAttemptsLeft_readsLegacyCounter() throws {
        try secureStorage.store("2", at: .pinAttemptsLeft)

        XCTAssertEqual(try sessionRepository.getPinAttemptsLeft(), 2)
    }

    func test_getPinAttemptsLeft_throwsOnCorruptCounter() throws {
        try secureStorage.store("-1", at: .pinAttemptsLeft)
        XCTAssertThrowsError(try sessionRepository.getPinAttemptsLeft()) { error in
            XCTAssertTrue(isCorrupt(error))
        }

        try secureStorage.store("abc", at: .pinAttemptsLeft)
        XCTAssertThrowsError(try sessionRepository.getPinAttemptsLeft()) { error in
            XCTAssertTrue(isCorrupt(error))
        }

        try keychainRepository.store(Data([0xff, 0xfe]), at: attemptsKey)
        XCTAssertThrowsError(try sessionRepository.getPinAttemptsLeft()) { error in
            XCTAssertTrue(isCorrupt(error))
        }
    }

    func test_resetAttempts_reportsAnUnavailableCounter() {
        keychain.failingStoreKeys = [attemptsKey]

        XCTAssertThrowsError(try subject.resetNumberOfAttemptsAfterValidAuthMethod()) { error in
            XCTAssertTrue(isAttemptsLeftStorageFailure(error))
        }
    }

    func test_fetchAttemptsLeft_reseedsCorruptCounters() throws {
        try secureStorage.store("-1", at: .pinAttemptsLeft)
        XCTAssertEqual(try subject.fetchAttemptsLeft(), 3)
        XCTAssertEqual(try storedAttemptsLeft(), "3")

        try secureStorage.store("abc", at: .pinAttemptsLeft)
        XCTAssertEqual(try subject.fetchAttemptsLeft(), 3)
        XCTAssertEqual(try storedAttemptsLeft(), "3")

        try keychainRepository.store(Data([0xff, 0xfe]), at: attemptsKey)
        XCTAssertEqual(try subject.fetchAttemptsLeft(), 3)
        XCTAssertEqual(try storedAttemptsLeft(), "3")
    }

    func test_fetchAttemptsLeft_reseedsMissingCounter() throws {
        XCTAssertEqual(try subject.fetchAttemptsLeft(), 3)
        XCTAssertEqual(try storedAttemptsLeft(), "3")
    }

    func test_fetchAttemptsLeft_reportsFailedReseed() {
        keychain.failingStoreKeys = [attemptsKey]

        XCTAssertThrowsError(try subject.fetchAttemptsLeft()) { error in
            XCTAssertTrue(isAttemptsLeftStorageFailure(error))
        }
        XCTAssertNil(subject.attemptsLeft())
    }

    func test_fetchAttemptsLeft_reportsUnreadableCounter() throws {
        try secureStorage.store("2", at: .pinAttemptsLeft)
        keychain.failingGetKeys = [attemptsKey]

        XCTAssertThrowsError(try subject.fetchAttemptsLeft()) { error in
            XCTAssertTrue(isAttemptsLeftStorageFailure(error))
        }
        XCTAssertNil(subject.attemptsLeft())
    }

    func test_attemptsAlreadySpent_neverTouchesTheCounterOfUnrecoverableUsers() {
        XCTAssertFalse(subject.recoverableUserHasAttemptsAlreadySpent())
        XCTAssertThrowsError(try storedAttemptsLeft()) { error in
            XCTAssertEqual((error as? MuunError)?.kind as? SecureStorage.Errors, .itemNotFound)
        }
    }

    func test_attemptsAlreadySpent_comparesAgainstTheMaximum() throws {
        setRecoverableUser()

        try secureStorage.store("2", at: .pinAttemptsLeft)
        XCTAssertTrue(subject.recoverableUserHasAttemptsAlreadySpent())

        try secureStorage.store("3", at: .pinAttemptsLeft)
        XCTAssertFalse(subject.recoverableUserHasAttemptsAlreadySpent())
    }

    func test_attemptsAlreadySpent_isFalseWithAnUnreadableCounter() throws {
        setRecoverableUser()
        try secureStorage.store("2", at: .pinAttemptsLeft)
        keychain.failingGetKeys = [attemptsKey]

        XCTAssertFalse(subject.recoverableUserHasAttemptsAlreadySpent())
    }

    func test_isValid_missingCounter_logsOutOnTheThirdFailure() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)

        assertCheck(subject.isValid(pin: wrongPin), "invalid(isUnrecoverableUser: false)")
        assertCheck(subject.isValid(pin: wrongPin), "invalid(isUnrecoverableUser: false)")
        assertCheck(subject.isValid(pin: wrongPin), "noMoreAttempts")
        XCTAssertEqual(logoutAction.runCount, 1)
    }

    func test_isValid_unreadableCounter_givesNoVerdict() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("2", at: .pinAttemptsLeft)
        keychain.failingGetKeys = [attemptsKey]

        assertCheck(subject.isValid(pin: pin), "unreadable")
        assertCheck(subject.isValid(pin: wrongPin), "unreadable")
        XCTAssertFalse(keychain.readKeys.contains(pinKey))
        XCTAssertEqual(try storedAttemptsLeft(), "2")
        XCTAssertEqual(logoutAction.runCount, 0)
    }

    func test_isValid_failedReseed_givesNoVerdict() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        keychain.failingStoreKeys = [attemptsKey]

        assertCheck(subject.isValid(pin: pin), "unreadable")
        assertCheck(subject.isValid(pin: wrongPin), "unreadable")
        XCTAssertFalse(keychain.readKeys.contains(pinKey))
    }

    func test_isValid_exhaustedCounter_logsOutWithoutCheckingThePin() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("0", at: .pinAttemptsLeft)

        assertCheck(subject.isValid(pin: pin), "noMoreAttempts")
        assertCheck(subject.isValid(pin: wrongPin), "noMoreAttempts")
        XCTAssertFalse(keychain.readKeys.contains(pinKey))
        XCTAssertEqual(logoutAction.runCount, 2)
    }

    func test_isValid_lastAttempt_validPinUnlocks() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("1", at: .pinAttemptsLeft)

        assertCheck(subject.isValid(pin: pin), "valid")
        XCTAssertEqual(try storedAttemptsLeft(), "3")
        XCTAssertEqual(logoutAction.runCount, 0)
    }

    func test_isValid_unfinishedLogout_keepsTheCounterExhausted() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("1", at: .pinAttemptsLeft)

        // The fake logout wipes nothing, as if the app died before the wipe ran.
        assertCheck(subject.isValid(pin: wrongPin), "noMoreAttempts")
        XCTAssertEqual(try storedAttemptsLeft(), "0")

        assertCheck(subject.isValid(pin: pin), "noMoreAttempts")
        XCTAssertEqual(logoutAction.runCount, 2)
    }

    func test_isValid_failedFinalWrite_stillLogsOut() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("1", at: .pinAttemptsLeft)
        keychain.failingStoreKeys = [attemptsKey]

        assertCheck(subject.isValid(pin: wrongPin), "noMoreAttempts")
        XCTAssertEqual(logoutAction.runCount, 1)
        XCTAssertEqual(try storedAttemptsLeft(), "1")
    }

    func test_isValid_failedReset_neverUnlocks() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("2", at: .pinAttemptsLeft)
        keychain.failingStoreKeys = [attemptsKey]

        assertCheck(subject.isValid(pin: pin), "unreadable")
        XCTAssertEqual(try storedAttemptsLeft(), "2")
    }

    func test_isValid_failedDecrement_givesNoVerdict() throws {
        setRecoverableUser()
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("2", at: .pinAttemptsLeft)
        keychain.failingStoreKeys = [attemptsKey]

        assertCheck(subject.isValid(pin: wrongPin), "unreadable")
        XCTAssertEqual(try storedAttemptsLeft(), "2")
    }

    func test_isValid_unrecoverableUser_ignoresTheCounter() throws {
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("0", at: .pinAttemptsLeft)

        assertCheck(subject.isValid(pin: pin), "valid")
        assertCheck(subject.isValid(pin: wrongPin), "invalid(isUnrecoverableUser: true)")
        XCTAssertFalse(keychain.readKeys.contains(attemptsKey))
        XCTAssertEqual(logoutAction.runCount, 0)
    }

    func test_isValid_unrecoverableUser_neverSpendsAttempts() throws {
        try secureStorage.store(pin, at: .pin)
        try secureStorage.store("3", at: .pinAttemptsLeft)

        for _ in 0..<5 {
            assertCheck(subject.isValid(pin: wrongPin), "invalid(isUnrecoverableUser: true)")
        }
        XCTAssertEqual(try storedAttemptsLeft(), "3")
        XCTAssertEqual(logoutAction.runCount, 0)
    }

    private func setRecoverableUser() {
        let userRepository: UserRepository = resolve()
        userRepository.setUser(User(
            id: 0,
            firstName: "Pepe",
            lastName: "Test",
            email: "pepe@test.com",
            phoneNumber: nil,
            profilePictureUrl: nil,
            primaryCurrency: "USD",
            isEmailVerified: true,
            hasPasswordChallengeKey: false,
            hasRecoveryCodeChallengeKey: true,
            hasP2PEnabled: false,
            createdAt: Date()
        ))
    }

    /// Reads the counter bypassing the fake, so a failing key doesn't hide what was stored.
    private func storedAttemptsLeft() throws -> String {
        return try keychainRepository.get(attemptsKey)
    }

    private func isCorrupt(_ error: Error) -> Bool {
        if case .pinAttemptsLeftCorrupt = (error as? MuunError)?.kind as? SessionRepository.Errors {
            return true
        }
        return false
    }

    /// True for a counter failure caused by the store, not by anything else in its way.
    private func isAttemptsLeftStorageFailure(_ error: Error) -> Bool {
        guard case .attemptsLeftUnavailable(let cause)
            = (error as? MuunError)?.kind as? ApplicationLockManager.Errors else {
            return false
        }
        return (cause as? MuunError)?.kind as? SecureKeyValueStoreError == .storageFailed
    }

    /// Matches the check by case name, so a failure says which case came back instead.
    private func assertCheck(
        _ check: ApplicationLockManager.PinCheck,
        _ expected: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let actual = String(describing: check)
        XCTAssertTrue(
            actual.hasPrefix(expected),
            "expected .\(expected), got .\(actual)",
            file: file,
            line: line
        )
    }
}

/// Fails reads and writes for the given keys and delegates the rest to the real keychain.
class FailingKeychainRepository: KeychainRepository {

    var failingGetKeys: Set<String> = []
    var failingStoreKeys: Set<String> = []
    private(set) var readKeys: Set<String> = []

    override func getData(_ key: String) throws -> Data {
        readKeys.insert(key)
        if failingGetKeys.contains(key) {
            throw MuunError(SecureStorage.Errors.secureStorageError)
        }
        return try super.getData(key)
    }

    override func store(_ data: Data, at key: String) throws {
        if failingStoreKeys.contains(key) {
            throw MuunError(SecureStorage.Errors.secureStorageError)
        }
        try super.store(data, at: key)
    }
}

/// Counts logouts without wiping anything.
class FakeLogoutAction: LogoutAction {

    var runCount = 0

    override func run(notifyHouston: Bool = true, preservePin: Bool = false) {
        runCount += 1
    }
}
