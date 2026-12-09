//
//  OrderSummaryViewModel.swift
//  falcon
//
//  Created by Federico Jordán on 30/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

struct OrderSummaryViewModel {
    let providerColor: UIColor
    let providerUrl: URL?
    let providerName: String
    let securityCardImageURL: String
    /// Multi-line "ship to" summary: name, address, zip/city/country and email.
    let shipTo: String
    let breakdown: BreakdownViewModel
    let options: [DeliveryMethodOptionViewModel]

    struct BreakdownViewModel {
        let price: String
        let shippingAndTaxes: String
        let total: String
        /// The unit the amounts are displayed in ("BTC" or the fiat code), shown
        /// underlined next to "Total" as the currency-toggle affordance.
        let currencyCode: String
    }
}

struct DeliveryMethodOptionViewModel {
    let speed: DeliveryOption.Speed
    let surcharge: Decimal
    let currencyCode: String
    let isSelected: Bool
    /// Whether the option is one of several the user can pick: with a single delivery
    /// speed the row shows no radio or price and doesn't react to taps.
    let isPickable: Bool
    let providerColor: UIColor

    var costLabel: String {
        guard surcharge != 0 else { return L10n.DeliveryMethodPicker.free }
        return MonetaryAmount(amount: surcharge, currency: currencyCode).toAmountPlusCode()
    }

    var title: String {
        switch speed {
        case .standard: return L10n.DeliveryMethodPicker.standardShipping
        case .express: return L10n.DeliveryMethodPicker.expressShipping
        }
    }

    var eta: String {
        switch speed {
        case .standard: return L10n.DeliveryMethodPicker.standardEta
        case .express: return L10n.DeliveryMethodPicker.expressEta
        }
    }

    var subtitle: String {
        isPickable ? "\(eta) • \(costLabel)" : eta
    }

    func withSelected(_ isSelected: Bool) -> DeliveryMethodOptionViewModel {
        DeliveryMethodOptionViewModel(
            speed: speed,
            surcharge: surcharge,
            currencyCode: currencyCode,
            isSelected: isSelected,
            isPickable: isPickable,
            providerColor: providerColor
        )
    }
}
