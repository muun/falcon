//
//  UIBackgroundTaskTest.swift
//  falconTests
//
//  Created by Tobias Brandy on 19/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

@testable import Muun
import UIKit
import XCTest

class UIBackgroundTaskTest: MuunTestCase {

    private var application: FakeUIApplicationAdapter!

    override func setUp() {
        super.setUp()

        application = FakeUIApplicationAdapter()
    }

    func testBeginsWithItsName() {
        _ = UIBackgroundTask(application, "task") {}

        XCTAssertEqual(application.begun.map(\.name), ["task"])
        XCTAssertTrue(application.ended.isEmpty)
    }

    func testEndEndsTheTaskOnce() throws {
        let task = UIBackgroundTask(application, "task") {}
        let identifier = try XCTUnwrap(application.begun.first?.identifier)

        task.end()

        XCTAssertEqual(application.ended, [identifier])

        task.end()

        XCTAssertEqual(application.ended, [identifier])
    }

    func testExpirationEndsTheTaskOnceItsHandlerRan() throws {
        var endedOnExpiration: [UIBackgroundTaskIdentifier]?
        let task = UIBackgroundTask(application, "task") {
            endedOnExpiration = self.application.ended
        }
        let identifier = try XCTUnwrap(application.begun.first?.identifier)

        application.expire(identifier)

        XCTAssertEqual(endedOnExpiration, [])
        XCTAssertEqual(application.ended, [identifier])

        task.end()

        XCTAssertEqual(application.ended, [identifier])
    }

    func testEndEndsNothingWhenTheTaskDidNotBegin() {
        application.beginReturnsInvalid = true
        let task = UIBackgroundTask(application, "task") {}

        task.end()

        XCTAssertTrue(application.ended.isEmpty)
    }
}
