//
//  UIBackgroundTask.swift
//  falcon
//
//  Created by Tobias Brandy on 19/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

/// A UIKit background task that ends once, from any thread. On expiration it ends before the
/// expiration handler returns.
final class UIBackgroundTask {
    private let application: UIApplicationAdapter
    private let lock = NSLock()
    private var identifier = UIBackgroundTaskIdentifier.invalid

    init(_ application: UIApplicationAdapter, _ name: String, onExpiration: @escaping () -> Void) {
        self.application = application
        let identifier = application.beginBackgroundTask(withName: name) {
            onExpiration()
            self.end()
        }
        lock.withLock { self.identifier = identifier }
    }

    func end() {
        let identifier = lock.withLock {
            defer { self.identifier = .invalid }
            return self.identifier
        }
        if identifier != .invalid {
            application.endBackgroundTask(identifier)
        }
    }
}
