//
//  OrderSummaryPresenter.swift
//  falcon
//
//  Created by Federico Jordán on 30/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

protocol OrderSummaryPresenterDelegate: BasePresenterDelegate {
    func onLoad(_ viewModel: OrderSummaryViewModel)
    func onChange(
        selectedSpeed: DeliveryOption.Speed,
        breakdown: OrderSummaryViewModel.BreakdownViewModel
    )
}

final class OrderSummaryPresenter<Delegate: OrderSummaryPresenterDelegate>: BasePresenter<Delegate> {

    struct State {
        let countryCode: String
        let cardUuid: String
        let shippingValues: ShippingFormValues
    }

    private let fetchDetailAction: FetchSecurityCardDetailAction = resolve()
    private let state: State
    private var selectedDeliverySpeed: DeliveryOption.Speed
    private var detail: SecurityCardDetail?
    /// Created once the detail arrives: the price currency is only known after the fetch.
    private var priceCurrencyToggle: CardPriceCurrencyToggle?

    // TODO: derive options (and surcharges) from provider + country.
    private let deliveryOptions: [DeliveryOption] = [
        DeliveryOption(speed: .standard, surcharge: 0),
        DeliveryOption(speed: .express, surcharge: 15)
    ]

    init(delegate: Delegate, state: State) {
        self.state = state
        self.selectedDeliverySpeed = deliveryOptions.first?.speed ?? .standard
        super.init(delegate: delegate)
    }

    func load() {
        // FIXME: reuses the card detail endpoint; order summary should get its
        // own dedicated libwallet endpoint (agreed: one endpoint per screen).
        fetchDetailAction.run(
            countryCode: state.countryCode,
            cardUuid: state.cardUuid
        ) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let detail):
                self.detail = detail
                self.priceCurrencyToggle = CardPriceCurrencyToggle(
                    currencyCode: detail.provider.cardPrice.currencyCode
                )
                self.delegate.onLoad(self.buildViewModel())
            case .failure(let error):
                self.handleError(error)
            }
        }
    }

    func didChangeDeliverySpeed(_ speed: DeliveryOption.Speed) {
        selectedDeliverySpeed = speed
        delegate.onChange(selectedSpeed: speed, breakdown: buildBreakdown())
    }

    func didTapCurrencyToggle() {
        guard priceCurrencyToggle?.toggle() == true else { return }
        delegate.onChange(selectedSpeed: selectedDeliverySpeed, breakdown: buildBreakdown())
    }

    var providerName: String {
        detail?.provider.name ?? ""
    }

    var countryCode: String {
        state.countryCode
    }

    var cardUuid: String {
        state.cardUuid
    }

    var currencyCode: String {
        detail?.provider.cardPrice.currencyCode ?? ""
    }

    // MARK: - Private

    private var providerURL: URL? {
        detail?.provider.siteURL
    }

    private var cardPriceAmount: Decimal {
        detail?.provider.cardPrice.amount ?? 0
    }

    private var providerColor: UIColor {
        guard let detail = detail else { return .clear }
        return UIColor(rgbHex: detail.provider.lightTheme.primaryColorHex)
    }

    private func buildViewModel() -> OrderSummaryViewModel {
        return OrderSummaryViewModel(
            providerColor: providerColor,
            providerUrl: providerURL,
            providerName: providerName,
            securityCardImageURL: detail?.card.imageURL ?? "",
            shipTo: buildShipTo(),
            breakdown: buildBreakdown(),
            options: buildOptions()
        )
    }

    /// Mirrors the prototype: name, address, "1000 Bruxelles, Belgium" and email, one per
    /// line — no state, and the country without its flag (`shippingValues.country` is
    /// "🇧🇪 Belgium").
    private func buildShipTo() -> String {
        let values = state.shippingValues
        return [
            values.fullName,
            values.shippingAddress,
            "\(values.zipCode) \(values.city), \(countryName(from: values))",
            values.email
        ].joined(separator: "\n")
    }

    private func countryName(from values: ShippingFormValues) -> String {
        let country = values.country
            .split(separator: " ")
            .dropFirst()
            .joined(separator: " ")
        return country.isEmpty ? values.country : country
    }

    // MARK: - Delivery options

    private func buildOptions() -> [DeliveryMethodOptionViewModel] {
        deliveryOptions.map { option in
            DeliveryMethodOptionViewModel(
                speed: option.speed,
                surcharge: option.surcharge,
                currencyCode: currencyCode,
                isSelected: option.speed == selectedDeliverySpeed,
                isPickable: deliveryOptions.count > 1,
                providerColor: providerColor
            )
        }
    }

    var orderTotal: Decimal {
        cardPriceAmount + selectedSurcharge
    }

    private var selectedSurcharge: Decimal {
        let selectedDeliveryOption = deliveryOptions.first { $0.speed == selectedDeliverySpeed }
        return selectedDeliveryOption?.surcharge ?? 0
    }

    // MARK: - Breakdown

    // TODO: replace mocked shipping/taxes with real calculations from provider pricing.
    private func buildBreakdown() -> OrderSummaryViewModel.BreakdownViewModel {
        let price = cardPriceAmount
        let shippingAndTaxes = selectedSurcharge // taxes are 0 while mocked
        return OrderSummaryViewModel.BreakdownViewModel(
            price: format(price),
            shippingAndTaxes: format(shippingAndTaxes),
            total: format(price + shippingAndTaxes),
            currencyCode: displayCurrencyCode
        )
    }

    private var displayCurrencyCode: String {
        priceCurrencyToggle?.displayCode ?? currencyCode
    }

    private func format(_ amount: Decimal) -> String {
        priceCurrencyToggle?.format(amount) ?? ""
    }
}
