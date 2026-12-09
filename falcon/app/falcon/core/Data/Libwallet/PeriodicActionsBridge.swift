//
//  PeriodicActionsBridge.swift
//  falcon
//
//  Created by Tobias Brandy on 13/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Libwallet
import RxBlocking
import RxSwift

class PeriodicActionsBridge: NSObject, App_provided_dataPeriodicActionsBridgeProtocol {

    private let fetchNotificationsAction: FetchNotificationsAction
    private let realTimeDataAction: RealTimeDataAction
    private let refreshInvoicesAction: RefreshInvoicesAction
    private let syncExternalAddressesAction: SyncExternalAddresses

    init(
        fetchNotificationsAction: FetchNotificationsAction,
        realTimeDataAction: RealTimeDataAction,
        refreshInvoicesAction: RefreshInvoicesAction,
        syncExternalAddressesAction: SyncExternalAddresses
    ) {
        self.fetchNotificationsAction = fetchNotificationsAction
        self.realTimeDataAction = realTimeDataAction
        self.refreshInvoicesAction = refreshInvoicesAction
        self.syncExternalAddressesAction = syncExternalAddressesAction
    }

    func pullNotifications(_ timeoutMillis: Int64) throws {
        try runAndWait(fetchNotificationsAction, timeoutMillis: timeoutMillis) {
            self.fetchNotificationsAction.run()
        }
    }

    func syncRealTimeData(_ timeoutMillis: Int64) throws {
        try runAndWait(realTimeDataAction, timeoutMillis: timeoutMillis) {
            self.realTimeDataAction.run()
        }
    }

    func registerInvoices(_ timeoutMillis: Int64) throws {
        try runAndWait(refreshInvoicesAction, timeoutMillis: timeoutMillis) {
            self.refreshInvoicesAction.run()
        }
    }

    func syncExternalAddressIndexes(_ timeoutMillis: Int64) throws {
        try runAndWait(syncExternalAddressesAction, timeoutMillis: timeoutMillis) {
            self.syncExternalAddressesAction.run()
        }
    }

    /// Starts `action` with `run`, and blocks until that run ends. It throws the run's error, or
    /// `RxError.timeout` when the run doesn't end within `timeoutMillis`.
    ///
    /// An `AsyncAction` doesn't hand out its runs. It only reports them through the state it
    /// keeps (empty, loading, value or error), so this waits by listening to that state:
    ///
    /// - A run's value or error stays stored until a listener reads it. One stored by a run that
    ///   ended with nobody listening, like a run an earlier call stopped waiting for, would look
    ///   like the end of this run. So every state before a loading one is skipped, and the first
    ///   value or error after it is the end of this run.
    /// - `run` is called once the listener is subscribed, so this run's loading state and end
    ///   can't happen before the listener sees them.
    /// - When a run is already in progress, the stored state is its loading one and `run` does
    ///   nothing. This then waits for the end of that run, without starting another one.
    ///
    /// A timeout only stops the waiting. The run goes on, and when it ends with nobody listening,
    /// the next call skips its result.
    private func runAndWait<T>(
        _ action: AsyncAction<T>,
        timeoutMillis: Int64,
        run: @escaping () -> Void
    ) throws {
        let runEnd = action.getState()
            .skipWhile { $0.type != .LOADING }
            .filter { $0.type == .VALUE || $0.type == .ERROR }
            .take(1)
            .flatMap { state -> Observable<ActionState<T>> in
                if let error = state.getError() {
                    return .error(error)
                }
                return .just(state)
            }
            .do(onSubscribed: run)

        let result = runEnd
            .toBlocking(timeout: TimeInterval(timeoutMillis) / 1000)
            .materialize()

        if case .failed(_, let error) = result {
            throw error
        }
    }
}
