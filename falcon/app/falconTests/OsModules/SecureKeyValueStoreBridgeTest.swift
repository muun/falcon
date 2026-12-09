//
//  SecureKeyValueStoreBridgeTest.swift
//  falconTests
//

import XCTest
import Libwallet
@testable import Muun

class SecureKeyValueStoreBridgeTest: MuunTestCase {
    lazy var bridge: SecureKeyValueStoreBridge = resolve()

    func testPutWithNilArgsReportsStorageFailed() throws {
        let response = try bridge.put(nil, value: nil)

        XCTAssertEqual(response.statusCode, App_provided_dataSecureKvStatusStorageFailed)
    }

    func testPutWithNilKeyReportsStorageFailed() throws {
        let response = try bridge.put(nil, value: Data([1, 2, 3]))

        XCTAssertEqual(response.statusCode, App_provided_dataSecureKvStatusStorageFailed)
    }

    func testPutWithNilValueReportsStorageFailed() throws {
        let response = try bridge.put("key", value: nil)

        XCTAssertEqual(response.statusCode, App_provided_dataSecureKvStatusStorageFailed)
    }

    func testGetWithNilKeyReportsStorageFailed() throws {
        let response = try bridge.get(nil)

        XCTAssertEqual(response.statusCode, App_provided_dataSecureKvStatusStorageFailed)
        XCTAssertNil(response.value)
    }

    func testDeleteWithNilKeyReportsStorageFailed() throws {
        let response = try bridge.delete(nil)

        XCTAssertEqual(response.statusCode, App_provided_dataSecureKvStatusStorageFailed)
    }
}
