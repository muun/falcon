//
//  BackgroundActionsForegroundRunner.swift
//  falcon
//
//  Created by Tobias Brandy on 15/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import RxSwift

final class BackgroundActionsForegroundRunner {

    private enum Constants {
        static let cooldown: RxTimeInterval = .seconds(5 * 60)
    }

    private let isInForeground = BehaviorSubject(value: false)
    private let disposeBag = DisposeBag()

    /// Runs the due background actions whenever the app is in the foreground with the sync
    /// completed, at most once per cooldown. Each successful sync starts a fresh cooldown.
    init(scheduler: BackgroundActionsScheduler, sessionRepository: SessionRepository) {
        sessionRepository.watchSyncCompleted()
            // Launches rewrite "success" without a new sync.
            .distinctUntilChanged()
            .flatMapLatest { [isInForeground] isSyncCompleted -> Observable<Bool> in
                guard isSyncCompleted else { return .empty() }
                return isInForeground
                    .filter { $0 }
                    .throttle(Constants.cooldown, latest: false, scheduler: MainScheduler.instance)
            }
            .subscribe(onNext: { _ in scheduler.runNow() })
            .disposed(by: disposeBag)
    }

    func onEnterForeground() {
        isInForeground.onNext(true)
    }

    /// A run in flight goes on.
    func onEnterBackground() {
        isInForeground.onNext(false)
    }
}
