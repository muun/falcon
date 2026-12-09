//
//  BackgroundActionsRunEvent.swift
//  falcon
//
//  Created by Tobias Brandy on 19/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

struct BackgroundActionsRunEvent: AnalyticsEvent {

    enum Phase {
        case started(bgRefreshStatus: UIBackgroundRefreshStatus)
        case success(durationMs: Int)
        case failure(durationMs: Int, reason: FailureReason)
    }

    enum FailureReason {
        case timeout
        case stopped
        case error(type: String)
    }

    let runId: String
    let executionContext: BackgroundActionsExecutionContext
    let phase: Phase

    var name: String {
        switch phase {
        case .started:
            return "e_background_actions_run_started"
        case .success:
            return "e_background_actions_run_success"
        case .failure:
            return "e_background_actions_run_failure"
        }
    }

    var parameters: [String: AnalyticsValue]? {
        var parameters: [String: AnalyticsValue] = [
            "run_id": runId,
            "execution_context": executionContextName,
            "origin": origin
        ]

        switch phase {
        case .started(let bgRefreshStatus):
            parameters["bg_refresh_status"] = Self.name(of: bgRefreshStatus)

        case .success(let durationMs):
            parameters["duration_ms"] = durationMs

        case .failure(let durationMs, let reason):
            parameters["duration_ms"] = durationMs

            switch reason {
            case .timeout:
                parameters["reason"] = "timeout"
            case .stopped:
                parameters["reason"] = "stopped"
                parameters["stop_reason"] = stopReason
            case .error(let type):
                parameters["reason"] = "error"
                parameters["error"] = type
            }
        }

        return parameters
    }

    private var executionContextName: String {
        switch executionContext {
        case .foreground:
            return "foreground"
        case .backgroundRefresh:
            return "background_refresh"
        case .backgroundProcessing:
            return "background_processing"
        }
    }

    private var origin: String {
        switch executionContext {
        case .foreground:
            return "run_now"
        case .backgroundRefresh:
            return "refresh_task"
        case .backgroundProcessing:
            return "processing_task"
        }
    }

    private var stopReason: String {
        return executionContext == .foreground ? "UI_BACKGROUND_TASK_EXPIRED" : "BG_TASK_EXPIRED"
    }

    private static func name(of bgRefreshStatus: UIBackgroundRefreshStatus) -> String {
        switch bgRefreshStatus {
        case .available:
            return "available"
        case .denied:
            return "denied"
        case .restricted:
            return "restricted"
        @unknown default:
            return "unknown"
        }
    }
}
