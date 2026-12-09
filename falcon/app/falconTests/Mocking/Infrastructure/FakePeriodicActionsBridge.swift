//
//  FakePeriodicActionsBridge.swift
//  falconTests
//
//  Created by Tobias Brandy on 13/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Libwallet

class FakePeriodicActionsBridge: NSObject, App_provided_dataPeriodicActionsBridgeProtocol {

    private let lock = NSLock()
    private var _calls: [String] = []

    var calls: [String] {
        lock.withLock { _calls }
    }

    func pullNotifications(_ timeoutMillis: Int64) throws {
        record("pullNotifications")
    }

    func syncRealTimeData(_ timeoutMillis: Int64) throws {
        record("syncRealTimeData")
    }

    func registerInvoices(_ timeoutMillis: Int64) throws {
        record("registerInvoices")
    }

    func syncExternalAddressIndexes(_ timeoutMillis: Int64) throws {
        record("syncExternalAddressIndexes")
    }

    private func record(_ call: String) {
        lock.withLock { _calls.append(call) }
    }
}
