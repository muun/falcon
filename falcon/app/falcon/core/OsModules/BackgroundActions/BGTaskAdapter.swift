//
//  BGTaskAdapter.swift
//  falcon
//
//  Created by Tobias Brandy on 09/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import BackgroundTasks

protocol BGTaskAdapter: AnyObject {
    var expirationHandler: (() -> Void)? { get set }

    func setTaskCompleted(success: Bool)
}

class AppleBGTaskAdapter: BGTaskAdapter {
    private let task: BGTask

    init(task: BGTask) {
        self.task = task
    }

    var expirationHandler: (() -> Void)? {
        get { task.expirationHandler }
        set { task.expirationHandler = newValue }
    }

    func setTaskCompleted(success: Bool) {
        task.setTaskCompleted(success: success)
    }
}
