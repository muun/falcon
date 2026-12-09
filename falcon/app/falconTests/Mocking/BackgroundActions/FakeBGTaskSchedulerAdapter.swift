//
//  FakeBGTaskSchedulerAdapter.swift
//  falconTests
//
//  Created by Tobias Brandy on 06/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

@testable import Muun

import BackgroundTasks
import XCTest

class FakeBGTaskSchedulerAdapter: BGTaskSchedulerAdapter {

    private let lock = NSLock()

    private var _pending: [BGTaskRequest] = []
    private var _submitted: [BGTaskRequest] = []
    private var _cancelled: [String] = []
    private var _registered: [(identifier: String, queue: DispatchQueue?)] = []
    private var launchHandlers: [String: (BGTaskAdapter) -> Void] = [:]

    var submitError: Error?
    var answersPendingRequests = true
    var pendingRequestsExpectation: XCTestExpectation?
    var pendingRequestsHold: DispatchGroup?

    var pending: [BGTaskRequest] {
        get { lock.withLock { _pending } }
        set { lock.withLock { _pending = newValue } }
    }

    var submitted: [BGTaskRequest] {
        lock.withLock { _submitted }
    }

    var cancelled: [String] {
        lock.withLock { _cancelled }
    }

    var registered: [(identifier: String, queue: DispatchQueue?)] {
        lock.withLock { _registered }
    }

    func register(
        forTaskWithIdentifier identifier: String,
        using queue: DispatchQueue?,
        launchHandler: @escaping (BGTaskAdapter) -> Void
    ) -> Bool {
        lock.withLock {
            _registered.append((identifier, queue))
            launchHandlers[identifier] = launchHandler
        }
        return true
    }

    func launch(_ identifier: String, _ task: BGTaskAdapter) {
        let launchHandler = lock.withLock { launchHandlers[identifier] }
        launchHandler?(task)
    }

    func submit(_ taskRequest: BGTaskRequest) throws {
        try lock.withLock {
            if let submitError {
                throw submitError
            }

            _submitted.append(taskRequest)
            _pending.removeAll { $0.identifier == taskRequest.identifier }
            _pending.append(taskRequest)
        }
    }

    func cancel(taskRequestWithIdentifier identifier: String) {
        lock.withLock {
            _cancelled.append(identifier)
            _pending.removeAll { $0.identifier == identifier }
        }
    }

    func getPendingTaskRequests(
        completionHandler: @escaping @Sendable ([BGTaskRequest]) -> Void
    ) {
        pendingRequestsExpectation?.fulfill()
        pendingRequestsHold?.wait()

        guard answersPendingRequests else {
            return
        }

        let pending = self.pending
        DispatchQueue.global().async {
            completionHandler(pending)
        }
    }
}
