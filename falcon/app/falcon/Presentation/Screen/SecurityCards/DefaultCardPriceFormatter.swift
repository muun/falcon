//
//  DefaultCardPriceFormatter.swift
//  falcon
//
//  Created by Federico Jordán on 02/06/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Foundation

struct FormattedCardPrice {
    let price: String
    let shipping: String
}

protocol CardPriceFormatter: AnyObject {
    /// Formats a card price plus its shipping cost. When `showBTC` is true both are
    /// rendered in BTC using the satoshi amounts libwallet returns.
    func formatted(
        cardPrice: CardPrice,
        shippingPrice: CardPrice,
        showBTC: Bool
    ) -> FormattedCardPrice
    /// Formats a single card price, either in its fiat currency or in BTC (from sats).
    func format(_ price: CardPrice, showBTC: Bool) -> String
    /// Formats an arbitrary fiat amount. When `showBTC` is true it converts using the
    /// current exchange-rate window, returning nil if it's unavailable.
    func format(_ amount: Decimal, currencyCode: String, showBTC: Bool) -> String?
}

final class DefaultCardPriceFormatter: CardPriceFormatter {

    private let exchangeRateRepository: ExchangeRateWindowRepository

    init(exchangeRateRepository: ExchangeRateWindowRepository) {
        self.exchangeRateRepository = exchangeRateRepository
    }

    func formatted(
        cardPrice: CardPrice,
        shippingPrice: CardPrice,
        showBTC: Bool
    ) -> FormattedCardPrice {
        FormattedCardPrice(
            price: format(cardPrice, showBTC: showBTC),
            shipping: format(shippingPrice, showBTC: showBTC)
        )
    }

    func format(_ price: CardPrice, showBTC: Bool) -> String {
        if showBTC {
            return Satoshis(value: price.amountInSats).toBTC().toAmountPlusCode()
        }
        return MonetaryAmount(amount: price.amount, currency: price.currencyCode).toAmountPlusCode()
    }

    func format(_ amount: Decimal, currencyCode: String, showBTC: Bool) -> String? {
        if showBTC {
            guard let btc = btcAmount(amount, currencyCode: currencyCode) else { return nil }
            return MonetaryAmount(amount: btc, currency: "BTC").toAmountPlusCode()
        }
        return MonetaryAmount(amount: amount, currency: currencyCode).toAmountPlusCode()
    }

    /// Converts a fiat amount to BTC using the current exchange-rate window.
    private func btcAmount(_ amount: Decimal, currencyCode: String) -> Decimal? {
        guard let window = exchangeRateRepository.getExchangeRateWindow() else {
            return nil
        }
        let rate: Decimal
        do {
            rate = try window.rate(for: currencyCode)
        } catch {
            return nil
        }
        guard rate > 0 else {
            return nil
        }
        return amount / rate
    }
}
