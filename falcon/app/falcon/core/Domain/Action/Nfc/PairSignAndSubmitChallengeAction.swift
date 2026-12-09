import RxSwift

final class PairSignAndSubmitChallengeAction: Resolver {

    /// A step of pairing the tapped card.
    enum Step {
        /// The card is near the phone, and libwallet starts reading it.
        case cardDetected
        /// A step libwallet reported.
        case progress(SecurityCardPairProgress)
    }

    private let nfcSession: NfcSession = resolve()
    private let walletService: WalletService = resolve()

    /// Pairs the tapped card and emits each step of the pairing, on main.
    func run() -> Observable<Step> {
        let textProvider = SecurityCardTextProvider(flow: .pairing)
        return nfcSession
            .connect(textProvider: textProvider)
            // On main, foregroundScheduler delivers cardDetected before libwallet starts, so the
            // caller knows the card is being read before libwallet can call Houston.
            .observeOn(Scheduler.foregroundScheduler)
            .andThen(
                walletService.pairSignAndSubmitChallenge()
                    .map(Step.progress)
                    .startWith(.cardDetected)
            )
            // The NFC session is shared and not thread safe, so this action only touches it
            // from main.
            .observeOn(Scheduler.foregroundScheduler)
            .do(
                onNext: { step in
                    switch step {
                    case .cardDetected:
                        break
                    case .progress(.refreshingChallenge):
                        // The NFC alert covers the app, so the wait is told there.
                        self.nfcSession.updateMessage(textProvider.refreshingPairingChallenge)
                    case .progress(.challengeSigned):
                        // Once the card signed, only Houston's verification is left.
                        // NFC alert can be closed. It keeps its last text next to the checkmark.
                        self.nfcSession.updateMessage(textProvider.challengeSigned)
                        self.nfcSession.close()
                    case .progress(.completed):
                        break
                    }
                },
                onError: { _ in
                    self.nfcSession.close(withErrorMessage: "Pairing failed")
                },
                onDispose: {
                    self.nfcSession.close()
                }
            )
    }
}
