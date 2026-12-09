//
//  ShippingPresenter.swift
//  falcon
//
//  Created by Federico Jordán on 20/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

struct ShippingViewModel {
    let providerName: String
    let providerColor: UIColor
    let providerUrl: URL?
    let country: String
}

protocol ShippingPresenterDelegate: BasePresenterDelegate {
    func update(viewModel: ShippingViewModel)
    func displayFormErrors(_ errors: [ShippingFormField: String])
    func didValidateForm(values: ShippingFormValues)
    func didFailLoadingDetail()
    func clearFormFields(_ fields: Set<ShippingFormField>)
}

final class ShippingPresenter<Delegate: ShippingPresenterDelegate>: BasePresenter<Delegate> {

    struct State {
        let countryCode: String
        let cardUuid: String
    }

    private let fetchDetailAction: FetchSecurityCardDetailAction = resolve()
    private let getSecurityCardCountryAction: GetSecurityCardCountryAction = resolve()
    private let setSecurityCardCountryAction: SetSecurityCardCountryAction = resolve()
    private let state: State
    private var detail: SecurityCardDetail?

    var selectedCountryCode: String { getSecurityCardCountryAction.run().code }

    init(delegate: Delegate, state: State) {
        self.state = state
        super.init(delegate: delegate)
    }

    override func setUp() {
        super.setUp()
        // FIXME: reuses the card detail endpoint; shipping should get its own
        // dedicated libwallet endpoint (agreed: one endpoint per screen).
        fetchDetailAction.run(
            countryCode: state.countryCode,
            cardUuid: state.cardUuid
        ) { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let detail):
                self.detail = detail
                self.delegate.update(viewModel: self.buildViewModel(
                    detail: detail,
                    country: self.getSecurityCardCountryAction.run()
                ))
            case .failure(let error):
                self.delegate.didFailLoadingDetail()
                self.handleError(error)
            }
        }
    }

    /// Updates the shipping country from the picker, recording it as the shared
    /// selection so upstream screens (e.g. the marketplace) stay in sync.
    func update(country: Country) {
        // The entered address belongs to the previous country, so a country
        // change invalidates it.
        let hasCountryChanged = country.code != selectedCountryCode
        setSecurityCardCountryAction.run(country)
        if hasCountryChanged {
            delegate.clearFormFields([.shippingAddress, .city, .state, .zipCode])
        }
        guard let detail = detail else { return }
        delegate.update(viewModel: buildViewModel(detail: detail, country: country))
    }

    /// Validates the submitted form. On success the view advances to the order
    /// summary; otherwise per-field errors are pushed back to the view.
    func submit(_ values: ShippingFormValues) {
        let errors = validationErrors(for: values)
        guard errors.isEmpty else {
            delegate.displayFormErrors(errors)
            return
        }
        delegate.didValidateForm(values: values)
    }

    private func validationErrors(for values: ShippingFormValues) -> [ShippingFormField: String] {
        var errors: [ShippingFormField: String] = [:]

        let requiredFields: [(ShippingFormField, String, String)] = [
            (.fullName, values.fullName, L10n.ShippingFormView.fullNameRequired),
            (.email, values.email, L10n.ShippingFormView.emailRequired),
            (
                .shippingAddress,
                values.shippingAddress,
                L10n.ShippingFormView.shippingAddressRequired
            ),
            (.city, values.city, L10n.ShippingFormView.cityRequired),
            (.state, values.state, L10n.ShippingFormView.stateRequired),
            (.zipCode, values.zipCode, L10n.ShippingFormView.zipCodeRequired)
        ]

        for (key, value, message) in requiredFields where value.isEmpty {
            errors[key] = message
        }

        if !values.email.isEmpty && !EmailValidator.isValid(values.email) {
            errors[.email] = L10n.ShippingFormView.emailInvalid
        }

        return errors
    }

    private func buildViewModel(detail: SecurityCardDetail, country: Country) -> ShippingViewModel {
        return ShippingViewModel(
            providerName: detail.provider.name,
            providerColor: UIColor(rgbHex: detail.provider.lightTheme.primaryColorHex),
            providerUrl: detail.provider.siteURL,
            country: "\(country.flag) \(country.name)"
        )
    }
}
