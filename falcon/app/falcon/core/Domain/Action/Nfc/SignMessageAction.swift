//
//  SignMessageActionV2.swift
//  falcon
//
//  Created by Daniel Mankowski on 17/10/2025.
//  Copyright © 2025 muun. All rights reserved.
//

import RxSwift

final class SignMessageAction: Resolver {

    private let nfcSession: NfcSession = resolve()
    private let walletService: WalletService = resolve()
    private let disposeBag = DisposeBag()

    /// Signs with the tapped card and emits the firmware version it reported.
    func run() -> Single<String> {
        return Single.create { single in
            let connectionDisposable = self.nfcSession
                .connect(textProvider: SecurityCardTextProvider(flow: .challenge))
                .subscribe(onCompleted: {
                    AnalyticsHelper.logEvent(
                        SecurityCardTapEvent(type: .detected)
                    )
                    Logger.log(.debug, "Security card: tapping to sign (libwallet picks V2/V3)")
                    self.walletService.signMessageWithSecurityCard()
                        .subscribe(onSuccess: { firmwareVersion in
                            Logger.log(.debug, "Security card: sign completed OK")
                            single(.success(firmwareVersion))
                        }, onError: { error in
                            Logger.log(.debug, "Sign message error: \(error.localizedDescription)")
                            self.nfcSession.close(withErrorMessage: "Sign message failed")
                            single(.error(error))
                       }).disposed(by: self.disposeBag)
                }, onError: { error in
                    Logger.log(.err, "Can't connect security card: \(error.localizedDescription)")
                    self.nfcSession.close(withErrorMessage: "Can't connect security card")
                    single(.error(error))
                })

            return Disposables.create {
                connectionDisposable.dispose()
                self.nfcSession.close()
            }
        }
    }
}
