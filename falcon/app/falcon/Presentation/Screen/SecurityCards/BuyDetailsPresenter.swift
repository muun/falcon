//
//  BuyDetailsPresenter.swift
//  falcon
//
//  Created by Federico Jordán on 13/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

protocol BuyDetailsPresenterDelegate: BasePresenterDelegate {
    func update(viewModel: BuyDetailsViewModel)
}

final class BuyDetailsPresenter<Delegate: BuyDetailsPresenterDelegate>: BasePresenter<Delegate> {
    struct State {
        let countryCode: String
        let cardUuid: String
    }

    private let fetchDetailAction: FetchSecurityCardDetailAction = resolve()
    private let cardPriceFormatter: CardPriceFormatter = resolve()
    private let state: State
    private var isShowingBTC = false
    private var detail: SecurityCardDetail?

    init(delegate: Delegate, state: State) {
        self.state = state
        super.init(delegate: delegate)
    }

    override func setUp() {
        super.setUp()

        fetchDetailAction.run(
            countryCode: state.countryCode,
            cardUuid: state.cardUuid
        ) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let detail):
                self.detail = detail
                self.emit(detail: detail)
            case .failure(let error):
                self.handleError(error)
            }
        }
    }

    func togglePrice() -> SecurityCardFullPriceView.ViewModel? {
        guard let detail = detail else { return nil }
        isShowingBTC.toggle()
        return priceViewModel(detail: detail, showBTC: isShowingBTC)
    }

    private func emit(detail: SecurityCardDetail) {
        let name = detail.provider.name
        let description = SecurityCardProviderData.description(for: detail.provider.uuid)

        delegate.update(viewModel: BuyDetailsViewModel(
            title: name,
            description: L10n.BuyDetailsViewController.trustedBecause(description),
            providerColor: UIColor(rgbHex: detail.provider.lightTheme.primaryColorHex),
            imageURL: detail.card.imageURL,
            material: detail.card.material,
            shipsFrom: SecurityCardShippingFormatter.shipsFrom(
                countryCode: detail.provider.shippingCountryCode
            ),
            deliveryDays: SecurityCardShippingFormatter.deliveryDays(
                min: detail.provider.minShippingTimeDays,
                max: detail.provider.maxShippingTimeDays
            ),
            priceViewModel: priceViewModel(detail: detail, showBTC: false),
            ctaTitle: L10n.BuyDetailsViewController.goTo(name.uppercased())
        ))
    }

    private func priceViewModel(
        detail: SecurityCardDetail,
        showBTC: Bool
    ) -> SecurityCardFullPriceView.ViewModel {
        let formatted = cardPriceFormatter.formatted(
            cardPrice: detail.provider.cardPrice,
            shippingPrice: detail.provider.estimatedShippingPrice,
            showBTC: showBTC
        )
        return SecurityCardFullPriceView.ViewModel(
            price: formatted.price,
            shippingCost: formatted.shipping
        )
    }
}
