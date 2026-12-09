//
//  UIApplicationAdapter.swift
//  falcon
//
//  Created by Tobias Brandy on 19/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

protocol UIApplicationAdapter {
    var backgroundRefreshStatus: UIBackgroundRefreshStatus { get }

    func beginBackgroundTask(
        withName taskName: String?,
        expirationHandler handler: (() -> Void)?
    ) -> UIBackgroundTaskIdentifier

    func endBackgroundTask(_ identifier: UIBackgroundTaskIdentifier)
}

class AppleUIApplicationAdapter: UIApplicationAdapter {
    var backgroundRefreshStatus: UIBackgroundRefreshStatus {
        return UIApplication.shared.backgroundRefreshStatus
    }

    func beginBackgroundTask(
        withName taskName: String?,
        expirationHandler handler: (() -> Void)?
    ) -> UIBackgroundTaskIdentifier {
        return UIApplication.shared.beginBackgroundTask(
            withName: taskName,
            expirationHandler: handler
        )
    }

    func endBackgroundTask(_ identifier: UIBackgroundTaskIdentifier) {
        UIApplication.shared.endBackgroundTask(identifier)
    }
}
