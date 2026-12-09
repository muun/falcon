//
//  FakeUIApplicationAdapter.swift
//  falconTests
//
//  Created by Tobias Brandy on 19/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

@testable import Muun

import UIKit

class FakeUIApplicationAdapter: UIApplicationAdapter {

    struct BackgroundTask {
        let name: String?
        let identifier: UIBackgroundTaskIdentifier
    }

    private let lock = NSLock()

    private var _begun: [BackgroundTask] = []
    private var _ended: [UIBackgroundTaskIdentifier] = []
    private var expirationHandlers: [UIBackgroundTaskIdentifier: () -> Void] = [:]

    var beginReturnsInvalid = false
    let backgroundRefreshStatus = UIBackgroundRefreshStatus.available

    var begun: [BackgroundTask] {
        lock.withLock { _begun }
    }

    var ended: [UIBackgroundTaskIdentifier] {
        lock.withLock { _ended }
    }

    func beginBackgroundTask(
        withName taskName: String?,
        expirationHandler handler: (() -> Void)?
    ) -> UIBackgroundTaskIdentifier {
        lock.withLock {
            let identifier = beginReturnsInvalid
                ? UIBackgroundTaskIdentifier.invalid
                : UIBackgroundTaskIdentifier(rawValue: _begun.count + 1)
            _begun.append(BackgroundTask(name: taskName, identifier: identifier))
            if identifier != .invalid {
                expirationHandlers[identifier] = handler
            }
            return identifier
        }
    }

    func endBackgroundTask(_ identifier: UIBackgroundTaskIdentifier) {
        lock.withLock {
            _ended.append(identifier)
            expirationHandlers[identifier] = nil
        }
    }

    func expire(_ identifier: UIBackgroundTaskIdentifier) {
        let handler = lock.withLock { expirationHandlers[identifier] }
        handler?()
    }
}
