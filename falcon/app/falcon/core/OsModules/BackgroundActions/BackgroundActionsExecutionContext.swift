//
//  BackgroundActionsExecutionContext.swift
//  falcon
//
//  Created by Tobias Brandy on 15/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Foundation

enum BackgroundActionsExecutionContext {
    case foreground
    case backgroundRefresh
    case backgroundProcessing

    var timeoutInSeconds: TimeInterval {
        switch self {
        case .foreground:
            // A run is wrapped in a background task, so an app sent to the background mid-run
            // gets about 30 s to stop cleanly.
            return 30

        // A refresh task lasts 30 s and iOS calls the expiration handler 5 s before it ends.
        case .backgroundRefresh:
            return 25

        // A processing task lasts 300 s and iOS calls the expiration handler 5 s before it ends.
        case .backgroundProcessing:
            return 295
        }
    }
}
