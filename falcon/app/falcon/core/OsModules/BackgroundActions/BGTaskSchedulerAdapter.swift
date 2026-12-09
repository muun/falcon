//
//  BGTaskSchedulerAdapter.swift
//  falcon
//
//  Created by Tobias Brandy on 09/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import BackgroundTasks

protocol BGTaskSchedulerAdapter {
    /// Sets the handler iOS calls when it launches the app for the task with this identifier.
    func register(
        forTaskWithIdentifier identifier: String,
        using queue: DispatchQueue?,
        launchHandler: @escaping (BGTaskAdapter) -> Void
    ) -> Bool

    /// Asks iOS to launch the app later for the request's task, replacing a pending request for it.
    func submit(_ taskRequest: BGTaskRequest) throws

    /// Removes the pending request with this identifier.
    func cancel(taskRequestWithIdentifier identifier: String)

    /// Lists the submitted requests that iOS hasn't launched yet.
    func getPendingTaskRequests(completionHandler: @escaping @Sendable ([BGTaskRequest]) -> Void)
}

class AppleBGTaskSchedulerAdapter: BGTaskSchedulerAdapter {
    func register(
        forTaskWithIdentifier identifier: String,
        using queue: DispatchQueue?,
        launchHandler: @escaping (BGTaskAdapter) -> Void
    ) -> Bool {
        return BGTaskScheduler.shared.register(
            forTaskWithIdentifier: identifier,
            using: queue
        ) { task in
            launchHandler(AppleBGTaskAdapter(task: task))
        }
    }

    func submit(_ taskRequest: BGTaskRequest) throws {
        try BGTaskScheduler.shared.submit(taskRequest)
    }

    func cancel(taskRequestWithIdentifier identifier: String) {
        BGTaskScheduler.shared.cancel(taskRequestWithIdentifier: identifier)
    }

    func getPendingTaskRequests(completionHandler: @escaping @Sendable ([BGTaskRequest]) -> Void) {
        BGTaskScheduler.shared.getPendingTaskRequests(completionHandler: completionHandler)
    }
}
