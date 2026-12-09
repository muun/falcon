//
//  LoggerTests.swift
//  falconTests
//
//  Created by Federico Jordan on 26/11/2026.
//  Copyright © 2026 muun. All rights reserved.
//

@testable import Muun
import Security
import XCTest

class LoggerTests: MuunTestCase {

    private enum PrivateError: Error {
        case failed
    }

    private let deviceCheckError = NSError(domain: "com.apple.devicecheck.error", code: 0)

    func testGroupsByFunctionAndErrorNotByLine() {
        let before = transform(deviceCheckError, line: 152)
        let after = transform(deviceCheckError, line: 179)

        XCTAssertEqual(
            before.domain,
            "AppDelegate.swift generateDeviceToken() com.apple.devicecheck.error"
        )
        XCTAssertEqual(after.domain, before.domain)
        XCTAssertEqual(after.code, before.code)
        XCTAssertEqual(
            after.userInfo["caught_at"] as? String,
            "AppDelegate.swift 179 generateDeviceToken()"
        )
    }

    func testSeparatesDifferentErrorsInTheSameFunction() {
        let keychainError = NSError(
            domain: NSOSStatusErrorDomain,
            code: Int(errSecInteractionNotAllowed)
        )

        let keychain = transform(keychainError, line: 163)
        let deviceCheck = transform(deviceCheckError, line: 179)

        XCTAssertNotEqual(keychain.domain, deviceCheck.domain)
        XCTAssertEqual(keychain.code, Int(errSecInteractionNotAllowed))
    }

    func testDropsRuntimeAddressFromPrivateErrorTypes() {
        let privateError = transform(PrivateError.failed, line: 179)

        XCTAssertEqual(
            privateError.domain,
            "AppDelegate.swift generateDeviceToken() falconTests.LoggerTests.PrivateError"
        )
    }

    private func transform(_ error: Error, line: UInt) -> NSError {
        return Logger.transformError(
            error: error,
            filename: "falcon/AppDelegate.swift",
            line: line,
            funcName: "generateDeviceToken()"
        ) as NSError
    }
}
