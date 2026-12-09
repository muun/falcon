//
//  RealTimeDataActionTest.swift
//  falconTests
//
//  Copyright © 2026 muun. All rights reserved.
//

import XCTest
import RxBlocking
@testable import Muun

class RealTimeDataActionTest: MuunTestCase {

    private var action: RealTimeDataAction!
    private var houstonService: FakeHoustonService!
    private var exchangeRateWindowRepository: LogoutAfterNextReadExchangeRateWindowRepository!

    override func setUp() {
        super.setUp()

        houstonService = replace(.singleton, HoustonService.self, FakeHoustonService.init)
        exchangeRateWindowRepository = replace(
            .singleton,
            ExchangeRateWindowRepository.self,
            LogoutAfterNextReadExchangeRateWindowRepository.init
        )
        action = resolve()
    }

    func testARunRightAfterASyncServesTheStoredWindows() throws {
        action.run(forceUpdate: true)
        wait(for: action.getValue())

        action.run()
        let data = try XCTUnwrap(action.getValue().toBlocking().first())

        XCTAssertEqual(houstonService.fetchRealTimeDataCalledCount, 1)
        let fetched = houstonService.fetchRealTimeDataResult
        XCTAssertEqual(data.exchangeRateWindow.id, fetched.exchangeRateWindow.id)
        XCTAssertEqual(data.feeWindow.id, fetched.feeWindow.id)
    }

    func testARunWithAMissingWindowFetchesInsteadOfServingTheStoredData() {
        action.run(forceUpdate: true)
        wait(for: action.getValue())
        let preferences: Preferences = resolve()
        preferences.remove(key: .feeWindow)

        action.run()
        wait(for: action.getValue())

        XCTAssertEqual(houstonService.fetchRealTimeDataCalledCount, 2)
    }

    func testALogoutRightAfterTheWindowIsReadStillServesThatWindow() throws {
        action.run(forceUpdate: true)
        wait(for: action.getValue())
        let synced = try XCTUnwrap(exchangeRateWindowRepository.getExchangeRateWindow())
        exchangeRateWindowRepository.logOutAfterNextRead()

        action.run()
        let data = try XCTUnwrap(action.getValue().toBlocking().first())

        XCTAssertEqual(houstonService.fetchRealTimeDataCalledCount, 1)
        XCTAssertEqual(data.exchangeRateWindow.id, synced.id)
    }

    override func tearDown() {
        action.reset()
        super.tearDown()
    }

    func testTheSyncReplacesTheControlPlaneWithTheDevStub() {
        saveMarketplaceControlPlane(
            MarketplaceControlPlane(countries: ["AR"], listings: [], cards: [])
        )
        XCTAssertEqual(offeredCountryCodes(), ["AR"])

        action.run(forceUpdate: true)
        wait(for: action.getValue())

        let stubCountries = Set(MarketplaceControlPlaneDevStub.controlPlane.countries)
        XCTAssertEqual(offeredCountryCodes(eventuallyMatching: stubCountries), stubCountries)
    }

    private func saveMarketplaceControlPlane(_ controlPlane: MarketplaceControlPlane) {
        let walletService: WalletService = resolve()
        let saved = expectation(description: "control plane saved")
        walletService.saveSecurityCardsMarketplaceControlPlane(controlPlane) { result in
            if case .failure(let error) = result {
                XCTFail("Saving the control plane failed: \(error)")
            }
            saved.fulfill()
        }
        wait(for: [saved], timeout: 5)
    }

    private func offeredCountryCodes() -> [String] {
        let action: FetchSecurityCardsCountriesAction = resolve()
        let fetched = expectation(description: "countries fetched")
        var codes: [String] = []
        action.run { result in
            switch result {
            case .success(let countries):
                codes = countries.map { $0.code }
            case .failure(let error):
                XCTFail("Fetching the countries failed: \(error)")
            }
            fetched.fulfill()
        }
        wait(for: [fetched], timeout: 5)
        return codes
    }

    /// The sync saves the control plane without waiting for it, so a single read right after
    /// the sync could still find the marketplace closed.
    private func offeredCountryCodes(eventuallyMatching expected: Set<String>) -> Set<String> {
        let deadline = Date().addingTimeInterval(5)
        var offered = Set(offeredCountryCodes())
        while offered != expected && Date() < deadline {
            offered = Set(offeredCountryCodes())
        }
        return offered
    }
}

/// Reads through until armed; then serves one more read and returns nil after it, like a logout
/// `reset()` landing right after that read.
private final class LogoutAfterNextReadExchangeRateWindowRepository: ExchangeRateWindowRepository {

    private var logsOutAfterNextRead = false
    private var isLoggedOut = false

    func logOutAfterNextRead() {
        logsOutAfterNextRead = true
    }

    override func getExchangeRateWindow() -> ExchangeRateWindow? {
        guard !isLoggedOut else {
            return nil
        }
        isLoggedOut = logsOutAfterNextRead
        return super.getExchangeRateWindow()
    }
}
