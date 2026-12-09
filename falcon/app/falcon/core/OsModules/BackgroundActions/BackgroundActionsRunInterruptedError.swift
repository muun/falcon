//
//  BackgroundActionsRunInterruptedError.swift
//  falcon
//
//  Created by Tobias Brandy on 15/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Foundation

/// Raised when a RunDueBackgroundActions call ends before its run does, wrapped in `MuunError`.
enum BackgroundActionsRunInterruptedError: Error, ClassifiedError {

    case cancelled
    case timedOut

    var classification: ErrorClassification {
        switch self {
        case .cancelled, .timedOut:
            return .expected
        }
    }
}
