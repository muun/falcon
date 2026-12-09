//
//  FakeWalletService.swift
//  falconTests
//
//  Created by Tobias Brandy on 06/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

@testable import Muun

import Foundation
import NIO

class FakeWalletService: WalletService {

    struct Run {
        let executionContext: BackgroundActionsExecutionContext
        let timeoutInSeconds: TimeInterval
        let promise: EventLoopPromise<Void>
    }

    private let loop = EmbeddedEventLoop()
    private(set) var runs: [Run] = []

    override func runDueBackgroundActions(
        _ executionContext: BackgroundActionsExecutionContext,
        timeoutInSeconds: TimeInterval
    ) -> RunDueBackgroundActionsCall {
        let promise = loop.makePromise(of: Void.self)
        runs.append(Run(
            executionContext: executionContext,
            timeoutInSeconds: timeoutInSeconds,
            promise: promise
        ))

        return RunDueBackgroundActionsCall(
            response: promise.futureResult,
            cancel: { promise.fail(MuunError(BackgroundActionsRunInterruptedError.cancelled)) }
        )
    }
}
