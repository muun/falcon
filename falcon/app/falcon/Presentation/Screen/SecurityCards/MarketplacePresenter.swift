//
//  MarketplacePresenter.swift
//  falcon
//
//  Created by Federico Jordán on 15/01/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Foundation

/// View-ready representation of a marketplace provider. Combines the libwallet
/// data (uuid, theme, cards, prices) with the client-side provider name.
struct MarketplaceProviderViewModel {
    let uuid: String
    let name: String
    let primaryColorHex: UInt32
    let cards: [MarketplaceSecurityCard]
    let cardPrice: CardPrice
    let shippingPrice: CardPrice
}

protocol MarketplacePresenterDelegate: BasePresenterDelegate {
    func update(providers: [MarketplaceProviderViewModel])
    func showEmptyState(countryName: String)
}

final class MarketplacePresenter<Delegate: MarketplacePresenterDelegate>: BasePresenter<Delegate> {

    private let fetchMarketplaceAction: FetchMarketplaceByCountryAction = resolve()
    private let cardPriceFormatter: CardPriceFormatter = resolve()
    private let getSecurityCardCountryAction: GetSecurityCardCountryAction = resolve()
    private let setSecurityCardCountryAction: SetSecurityCardCountryAction = resolve()

    var selectedCountryCode: String { getSecurityCardCountryAction.run().code }
    var selectedCountryFlag: String { getSecurityCardCountryAction.run().flag }

    func loadData(countryCode: String) {
        fetchMarketplaceAction.run(countryCode: countryCode) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let providers):
                if providers.isEmpty {
                    let country = self.getSecurityCardCountryAction.run()
                    self.delegate.showEmptyState(countryName: country.name)
                } else {
                    self.delegate.update(providers: providers.map { $0.toViewModel() })
                }
            case .failure(let error):
                self.handleError(error)
            }
        }
    }

    /// Records the country selected in the marketplace so downstream screens
    /// (e.g. shipping) can default to it.
    func set(selectedCountry country: Country) {
        setSecurityCardCountryAction.run(country)
    }
}

private extension MarketplaceSecurityCardProvider {

    func toViewModel() -> MarketplaceProviderViewModel {
        MarketplaceProviderViewModel(
            uuid: uuid,
            name: name,
            primaryColorHex: lightTheme.primaryColorHex,
            cards: cards,
            cardPrice: cardPrice,
            shippingPrice: estimatedShippingPrice
        )
    }
}

// MARK: - CardPriceFormatter

extension MarketplacePresenter: CardPriceFormatter {

    func formatted(
        cardPrice: CardPrice,
        shippingPrice: CardPrice,
        showBTC: Bool
    ) -> FormattedCardPrice {
        cardPriceFormatter.formatted(
            cardPrice: cardPrice,
            shippingPrice: shippingPrice,
            showBTC: showBTC
        )
    }

    func format(_ price: CardPrice, showBTC: Bool) -> String {
        cardPriceFormatter.format(price, showBTC: showBTC)
    }

    func format(_ amount: Decimal, currencyCode: String, showBTC: Bool) -> String? {
        cardPriceFormatter.format(amount, currencyCode: currencyCode, showBTC: showBTC)
    }
}
