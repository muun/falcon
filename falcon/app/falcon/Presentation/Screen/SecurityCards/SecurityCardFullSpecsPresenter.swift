//
//  SecurityCardFullSpecsPresenter.swift
//  falcon
//
//  Created by Federico Jordán on 20/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

private enum FullSpecsSymbols {
    static let material = "shippingbox"
    static let thickness = "lineweight"
    static let weight = "scalemass"
    static let firmware = "chevron.left.forwardslash.chevron.right"
    static let packaging = "shippingbox"
    static let secureElement = "shield"
    static let shippedBy = "paperplane"
    static let from = "mappin"
    static let arrivesIn = "clock"
    static let shippingData = "trash"
}

/// Firmware is Muun's, so the "learn more" link is a fixed destination rather
/// than something the marketplace endpoints carry.
private let fullSpecsFirmwareURL = URL(string: "https://github.com/muun")

protocol SecurityCardFullSpecsPresenterDelegate: BasePresenterDelegate {
    func update(viewModel: SecurityCardFullSpecsViewModel)
}

final class SecurityCardFullSpecsPresenter
    <Delegate: SecurityCardFullSpecsPresenterDelegate>:
    BasePresenter<Delegate> {

    struct State {
        let countryCode: String
        let cardUuid: String
        let showsDeliveryEstimate: Bool
    }

    private let fetchFullSpecsAction: FetchSecurityCardFullSpecsAction = resolve()
    private let state: State

    init(delegate: Delegate, state: State) {
        self.state = state
        super.init(delegate: delegate)
    }

    override func setUp() {
        super.setUp()

        fetchFullSpecsAction.run(
            countryCode: state.countryCode,
            cardUuid: state.cardUuid
        ) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let specs):
                self.emit(specs)
            case .failure(let error):
                self.handleError(error)
            }
        }
    }

    private func emit(_ specs: SecurityCardFullSpecs) {
        let name = specs.provider.name
        let color = UIColor(rgbHex: specs.provider.lightTheme.primaryColorHex)

        delegate.update(viewModel: SecurityCardFullSpecsViewModel(
            title: name,
            providerColor: color,
            imageURL: specs.card.imageURL,
            heightMm: format(specs.card.heightMm),
            widthMm: format(specs.card.widthMm),
            sections: sections(specs: specs, providerName: name)
        ))
    }

    private func format(_ value: Float) -> String {
        String(format: "%g", Double(value))
    }

    private func sections(
        specs: SecurityCardFullSpecs,
        providerName: String
    ) -> [SecurityCardSpecsListView.ViewModel] {
        typealias SpecItem = SecurityCardSpecsListView.SpecItemViewModel
        let strings = L10n.SecurityCardFullSpecsViewController.self
        let card = specs.card

        let specifications: [SpecItem] = [
            SpecItem(
                symbol: FullSpecsSymbols.material,
                label: strings.material,
                value: card.material.displayName,
                additionalHTMLData: nil
            ),
            SpecItem(
                symbol: FullSpecsSymbols.thickness,
                label: strings.thickness,
                value: strings.mmFormat(format(card.thicknessMm)),
                additionalHTMLData: nil
            ),
            SpecItem(
                symbol: FullSpecsSymbols.weight,
                label: strings.weight,
                value: strings.weightFormat(format(card.weightGrams)),
                additionalHTMLData: nil
            )
        ]

        let security: [SpecItem] = [
            SpecItem(
                symbol: FullSpecsSymbols.secureElement,
                label: strings.secureElement,
                value: card.secureElement.displayName,
                additionalHTMLData: strings.secureElementInfoHTML
            ),
            SpecItem(
                symbol: FullSpecsSymbols.firmware,
                label: strings.firmware,
                value: strings.firmwareDesignedByMuun,
                additionalHTMLData: fullSpecsFirmwareURL.map {
                    strings.firmwareInfoHTMLFormat($0.absoluteString)
                }
            ),
            SpecItem(
                symbol: FullSpecsSymbols.packaging,
                label: strings.packaging,
                value: strings.packagingTamperResistant,
                additionalHTMLData: nil
            )
        ]

        var delivery: [SpecItem] = [
            SpecItem(
                symbol: FullSpecsSymbols.shippedBy,
                label: strings.shippedBy,
                value: providerName,
                additionalHTMLData: nil
            ),
            SpecItem(
                symbol: FullSpecsSymbols.from,
                label: strings.from,
                value: SecurityCardShippingFormatter.shipsFrom(
                    countryCode: specs.provider.shippingCountryCode
                ),
                additionalHTMLData: nil
            )
        ]

        if state.showsDeliveryEstimate {
            delivery.append(SpecItem(
                symbol: FullSpecsSymbols.arrivesIn,
                label: strings.arrivesIn,
                value: SecurityCardShippingFormatter.deliveryDays(
                    min: specs.provider.minShippingTimeDays,
                    max: specs.provider.maxShippingTimeDays
                ),
                additionalHTMLData: nil
            ))
        }

        delivery.append(SpecItem(
            symbol: FullSpecsSymbols.shippingData,
            label: strings.shippingData,
            value: strings.shippingDataVariesByProvider,
            additionalHTMLData: strings.shippingDataInfoHTML
        ))

        return [
            .init(title: strings.specifications, rows: specifications),
            .init(title: strings.security, rows: security),
            .init(title: strings.delivery, rows: delivery)
        ]
    }
}
