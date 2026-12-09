//
//  ExchangeRateWindowRepositoryTests.swift
//  falconTests
//
//  Created by Federico Jordán on 12/08/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import XCTest
import GRDB
@testable import Muun

class ExchangeRateWindowRepositoryTests: MuunTestCase {

    private let window = ExchangeRateWindow(
        id: 1234,
        fetchDate: Date(),
        rates: ["USD": 67890.5, "BTC": 1]
    )

    func testGetReturnsNilWhenNothingStored() {
        let repository: ExchangeRateWindowRepository = resolve()

        XCTAssertNil(repository.getExchangeRateWindow())
    }

    func testSetThenGetReturnsWindow() {
        let repository: ExchangeRateWindowRepository = resolve()

        repository.setExchangeRateWindow(window)

        assertEqualToFixture(repository.getExchangeRateWindow())
    }

    func testWindowSurvivesTheInMemoryCache() {
        let repository: ExchangeRateWindowRepository = resolve()

        repository.setExchangeRateWindow(window)

        // A fresh instance has an empty cache, so it reads back from libwallet.
        let rehydrated = ExchangeRateWindowRepository(
            preferences: resolve(),
            walletService: resolve()
        )
        assertEqualToFixture(rehydrated.getExchangeRateWindow())
    }

    func testFailedSaveKeepsTheStoredWindowReadable() {
        let repository: ExchangeRateWindowRepository = resolve()
        repository.setExchangeRateWindow(window)

        // A fresh instance has an empty cache, like a new launch.
        let coldRepository = ExchangeRateWindowRepository(
            preferences: resolve(),
            walletService: resolve()
        )
        // libwallet rejects a window with a non-positive id, so this save fails.
        coldRepository.setExchangeRateWindow(
            ExchangeRateWindow(id: 0, fetchDate: Date(), rates: ["USD": 1])
        )

        assertEqualToFixture(coldRepository.getExchangeRateWindow())
    }

    func testFailedReadIsRetriedOnTheNextRead() {
        let repository: ExchangeRateWindowRepository = resolve()
        repository.setExchangeRateWindow(window)

        let walletService = LateConnectingWalletService()
        let rehydrated = ExchangeRateWindowRepository(
            preferences: resolve(),
            walletService: walletService
        )
        XCTAssertNil(rehydrated.getExchangeRateWindow())

        walletService.connectNow()

        assertEqualToFixture(rehydrated.getExchangeRateWindow())
    }

    func testSetWritesTheWindowThroughToPreferencesForDowngrades() {
        let repository: ExchangeRateWindowRepository = resolve()

        repository.setExchangeRateWindow(window)

        // Older versions read this exact preference with the legacy model.
        let preferences: Preferences = resolve()
        let legacyWindow: ExchangeRateWindow? = preferences.object(forKey: .exchangeRateWindow)
        assertEqualToFixture(legacyWindow)
    }

    func testResetDropsTheCachedWindow() throws {
        let repository: ExchangeRateWindowRepository = resolve()
        repository.setExchangeRateWindow(window)
        // Change what libwallet holds behind the cache's back.
        let newer = ExchangeRateWindow(id: 5678, fetchDate: Date(), rates: ["USD": 1])
        let walletService: WalletService = resolve()
        try walletService.saveExchangeRateWindow(newer)

        repository.reset()

        XCTAssertEqual(repository.getExchangeRateWindow()?.id, newer.id)
    }

    func testMigrationCopiesNativeWindowToLibwalletAndKeepsIt() throws {
        let preferences: Preferences = resolve()
        preferences.set(object: window, forKey: .exchangeRateWindow)

        let coordinator = try DatabaseCoordinator(
            queue: DatabaseQueue(),
            preferences: preferences,
            secureStorage: resolve(),
            walletService: resolve()
        )
        coordinator.migrate()

        let repository: ExchangeRateWindowRepository = resolve()
        assertEqualToFixture(repository.getExchangeRateWindow())
        // The native value is kept as downgrade insurance.
        let nativeWindow: ExchangeRateWindow? = preferences.object(forKey: .exchangeRateWindow)
        XCTAssertNotNil(nativeWindow)
    }

    private func assertEqualToFixture(_ actual: ExchangeRateWindow?) {
        guard let actual = actual else {
            XCTFail("Expected a window, got nil")
            return
        }
        XCTAssertEqual(actual.id, window.id)
        XCTAssertEqual(actual.rates, window.rates)
        // The canonical document stores the fetch date with millisecond precision.
        XCTAssertEqual(
            actual.fetchDate.timeIntervalSince1970,
            window.fetchDate.timeIntervalSince1970,
            accuracy: 0.001
        )
    }
}

/// Skips the connection on init, so its calls fail like an unreachable libwallet until
/// `connectNow()`.
private final class LateConnectingWalletService: WalletService {

    private var canConnect = false

    override func connect() {
        guard canConnect else {
            return
        }
        super.connect()
    }

    func connectNow() {
        canConnect = true
        connect()
    }
}
