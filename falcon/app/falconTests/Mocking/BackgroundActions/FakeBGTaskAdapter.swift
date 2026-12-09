//
//  FakeBGTaskAdapter.swift
//  falconTests
//
//  Created by Tobias Brandy on 06/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

@testable import Muun

import XCTest

class FakeBGTaskAdapter: BGTaskAdapter {

    private let lock = NSLock()
    private var _completions: [Bool] = []

    var expirationHandler: (() -> Void)?
    var completedExpectation: XCTestExpectation?

    var completions: [Bool] {
        lock.withLock { _completions }
    }

    func setTaskCompleted(success: Bool) {
        lock.withLock { _completions.append(success) }
        completedExpectation?.fulfill()
    }

    func expire() {
        expirationHandler?()
    }
}
