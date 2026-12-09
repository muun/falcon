//
//  ExchangeRateWindowRepository.swift
//  falcon
//
//  Created by Manu Herrera on 10/12/2018.
//  Copyright © 2018 muun. All rights reserved.
//

import Foundation
import RxSwift

/// Registered as a singleton: libwallet's key-value storage emits no change
/// notifications across the gRPC boundary, so this class holds an in-memory
/// cache to back the reactive access the UI needs.
public class ExchangeRateWindowRepository {

    private let preferences: Preferences
    private let walletService: WalletService

    private let windowSubject = BehaviorSubject<ExchangeRateWindow?>(value: nil)
    private var isLoaded = false
    private let loadLock = NSLock()

    public init(preferences: Preferences, walletService: WalletService) {
        self.preferences = preferences
        self.walletService = walletService
    }

    func setExchangeRateWindow(_ exchangeRateWindow: ExchangeRateWindow) {
        // Downgrade insurance: older versions read the window from this preference,
        // and the migration's preserved copy doesn't cover wallets whose first login
        // happened on this version, or that logged out (which wipes the preferences).
        // Deleted with the rest of the native persistence in the cleanup PR.
        preferences.set(object: exchangeRateWindow, forKey: .exchangeRateWindow)

        do {
            try walletService.saveExchangeRateWindow(exchangeRateWindow)
        } catch {
            // Log and continue: the next periodic refresh retries the save. The cache is left
            // as it was, so it never serves a window that libwallet doesn't hold, and a cold
            // cache still loads the one libwallet kept.
            Logger.log(error: error)
            return
        }

        // Mark as loaded so a concurrent loadIfNeeded() can't overwrite this fresher window
        // with the stale one it read from libwallet: it emits while holding the lock, so it
        // either already emitted or sees the flag and skips.
        loadLock.lock()
        isLoaded = true
        loadLock.unlock()

        windowSubject.onNext(exchangeRateWindow)
    }

    func watchExchangeRateWindow() -> Observable<ExchangeRateWindow?> {
        loadIfNeeded()
        return windowSubject.asObservable()
    }

    // FIXME: This shouldn't be public
    public func getExchangeRateWindow() -> ExchangeRateWindow? {
        loadIfNeeded()
        do {
            return try windowSubject.value()
        } catch {
            Logger.log(error: error)
            return nil
        }
    }

    /// Drops the cached window so the next read goes back to libwallet. Meant for
    /// logout, where the storage underneath was just wiped.
    func reset() {
        loadLock.lock()
        isLoaded = false
        loadLock.unlock()

        windowSubject.onNext(nil)
    }

    private func loadIfNeeded() {
        loadLock.lock()
        defer { loadLock.unlock() }

        guard !isLoaded else {
            return
        }

        do {
            let window = try walletService.getExchangeRateWindow()
            // Loaded even when nil: libwallet answered that it holds no window.
            isLoaded = true
            guard let window = window else {
                return
            }
            windowSubject.onNext(window)
        } catch {
            // Degrade to no window, leaving the cache unloaded so the next read retries:
            // callers treat it as a fresh install and force a refetch.
            Logger.log(error: error)
        }
    }

}
