//
//  BackgroundActionsTaskType.swift
//  falcon
//
//  Created by Tobias Brandy on 09/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import BackgroundTasks

enum BackgroundActionsTaskType: CaseIterable {
    case refresh
    case processing

    // iOS keeps pending requests under these ids, so they keep the Alarm System's name.
    var identifier: String {
        switch self {
        case .refresh:
            return "com.muun.falcon.alarm-refresh"
        case .processing:
            return "com.muun.falcon.alarm-processing"
        }
    }

    var executionContext: BackgroundActionsExecutionContext {
        switch self {
        case .refresh:
            return .backgroundRefresh
        case .processing:
            return .backgroundProcessing
        }
    }

    func request(earliestBeginDate: Date?) -> BGTaskRequest {
        let request: BGTaskRequest

        switch self {
        case .refresh:
            request = BGAppRefreshTaskRequest(identifier: identifier)

        case .processing:
            let processing = BGProcessingTaskRequest(identifier: identifier)
            processing.requiresNetworkConnectivity = true
            processing.requiresExternalPower = true
            request = processing
        }

        request.earliestBeginDate = earliestBeginDate

        return request
    }
}
