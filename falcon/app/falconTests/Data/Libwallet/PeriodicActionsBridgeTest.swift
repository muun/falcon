//
//  PeriodicActionsBridgeTest.swift
//  falconTests
//
//  Created by Tobias Brandy on 13/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

@testable import Muun
import RxSwift
import XCTest

class PeriodicActionsBridgeTest: MuunTestCase {

    private var refreshInvoicesAction: FakeRefreshInvoicesAction!
    private var syncExternalAddressesAction: FakeSyncExternalAddresses!
    private var bridge: PeriodicActionsBridge!

    override func setUp() {
        super.setUp()

        refreshInvoicesAction = replace(
            .singleton, RefreshInvoicesAction.self, FakeRefreshInvoicesAction.init
        )
        syncExternalAddressesAction = replace(
            .singleton, SyncExternalAddresses.self, FakeSyncExternalAddresses.init
        )
        bridge = PeriodicActionsBridge(
            fetchNotificationsAction: resolve(),
            realTimeDataAction: resolve(),
            refreshInvoicesAction: refreshInvoicesAction,
            syncExternalAddressesAction: syncExternalAddressesAction
        )
    }

    func testAnActionThatSucceedsReturns() {
        refreshInvoicesAction.result = .empty()

        XCTAssertNoThrow(try bridge.registerInvoices(1000))
    }

    func testAnActionThatFailsThrowsItsError() {
        let error = NSError(domain: "houston is down", code: 1)
        refreshInvoicesAction.result = .error(error)

        XCTAssertThrowsError(try bridge.registerInvoices(1000)) { thrown in
            XCTAssertEqual(thrown as NSError, error)
        }
    }

    func testAnActionThatDoesNotEndInTimeThrows() {
        refreshInvoicesAction.result = .never()

        let start = Date()
        XCTAssertThrowsError(try bridge.registerInvoices(100))
        let elapsed = Date().timeIntervalSince(start)

        XCTAssertGreaterThanOrEqual(elapsed, 0.1)
        XCTAssertLessThan(elapsed, 1)
    }

    func testARunInProgressIsWaitedFor() {
        let inProgress = PublishSubject<Void>()
        refreshInvoicesAction.result = inProgress.ignoreElements()
        refreshInvoicesAction.run()

        let error = NSError(domain: "houston is down", code: 1)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            inProgress.onError(error)
        }

        XCTAssertThrowsError(try bridge.registerInvoices(1000)) { thrown in
            XCTAssertEqual(thrown as NSError, error)
        }
    }

    func testSyncExternalAddressIndexesRunsTheAddressSyncAction() {
        let error = NSError(domain: "houston is down", code: 1)
        syncExternalAddressesAction.result = .error(error)

        XCTAssertThrowsError(try bridge.syncExternalAddressIndexes(1000)) { thrown in
            XCTAssertEqual(thrown as NSError, error)
        }
    }
}

private final class FakeRefreshInvoicesAction: RefreshInvoicesAction {

    var result: Completable = .empty()

    override func run() {
        runCompletable(result)
    }
}

private final class FakeSyncExternalAddresses: SyncExternalAddresses {

    var result: Completable = .empty()

    override func run() {
        runCompletable(result)
    }
}
