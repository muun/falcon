//
//  OrderSummaryView.swift
//  falcon
//
//  Created by Federico Jordán on 30/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

protocol OrderSummaryViewDelegate: AnyObject {
    func didChangeDeliverySpeed(_ speed: DeliveryOption.Speed)
    func didTapCurrencyToggle()
    func didTapSecurityCard()
    func didTapEditShipping()
}

/// Scrollable content of the order summary screen. The screen chrome (halo and pinned
/// CTA) lives in `OrderSummaryViewController`. Built once from the view model; only the
/// mutable parts (delivery picker selection and breakdown values) are updated in place.
final class OrderSummaryView: UIView {

    private enum Constants {
        static let amountsCrossfadeDuration: TimeInterval = 0.2
    }

    weak var delegate: OrderSummaryViewDelegate?

    private let contentStack = UIStackView()

    // Only the mutable subviews are retained; everything static is built and forgotten.
    private var deliveryPicker: DeliveryMethodPickerView?
    private var priceDetailsView: UIView?
    private let priceRow = OrderSummaryItemView()
    private let shippingAndTaxesRow = OrderSummaryItemView()
    private let totalValueLabel = UILabel()
    private let totalUnitButton = UIButton(type: .system)

    init() {
        super.init(frame: .zero)
        setUpContentStack()
        // Registered once here: configure(with:) can rebuild the content stack, and
        // re-adding the action there would stack a second handler on the same button.
        totalUnitButton.addAction(
            UIAction { [weak self] _ in self?.delegate?.didTapCurrencyToggle() },
            for: .touchUpInside
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    // MARK: - Configuration

    func configure(with viewModel: OrderSummaryViewModel) {
        contentStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        contentStack.addArrangedSubview(makeHeader())
        contentStack.addArrangedSubview(makeSecurityCardRow(viewModel))
        contentStack.addArrangedSubview(makeDivider())
        contentStack.addArrangedSubview(makeShipToRow(viewModel))
        contentStack.addArrangedSubview(makeDivider())
        contentStack.addArrangedSubview(makeDeliveryPicker(options: viewModel.options))
        contentStack.addArrangedSubview(makeDivider())

        let priceDetailsTitle = makePriceDetailsTitle()
        contentStack.addArrangedSubview(priceDetailsTitle)
        contentStack.addArrangedSubview(makePriceDetails())
        // The title sits tight to its rows.
        contentStack.setCustomSpacing(MuunTheme.Spacing.xs, after: priceDetailsTitle)
        configureBreakdown(viewModel.breakdown)
    }

    func updateSelection(_ speed: DeliveryOption.Speed) {
        deliveryPicker?.updateSelection(speed)
    }

    func configureBreakdown(
        _ breakdown: OrderSummaryViewModel.BreakdownViewModel,
        animated: Bool = false
    ) {
        let apply = {
            self.priceRow.configure(
                label: L10n.OrderSummaryViewController.cardPrice,
                value: breakdown.price
            )
            self.shippingAndTaxesRow.configure(
                label: L10n.OrderSummaryViewController.shippingAndTaxes,
                value: breakdown.shippingAndTaxes
            )
            self.totalValueLabel.text = breakdown.total
            self.totalUnitButton.setAttributedTitle(
                self.underlinedUnit(breakdown.currencyCode),
                for: .normal
            )
        }

        guard animated, let priceDetailsView = priceDetailsView else {
            apply()
            return
        }
        // Cross-dissolve so only the changed amounts visibly fade.
        UIView.transition(
            with: priceDetailsView,
            duration: Constants.amountsCrossfadeDuration,
            options: [.transitionCrossDissolve, .allowUserInteraction],
            animations: apply
        )
    }

    private func underlinedUnit(_ currencyCode: String) -> NSAttributedString {
        NSAttributedString(string: currencyCode, attributes: [
            .font: MuunTheme.Font.Body.lgStrong,
            .foregroundColor: MuunTheme.Color.Text.bodySecondary,
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ])
    }

    // MARK: - Building blocks

    private func setUpContentStack() {
        contentStack.axis = .vertical
        contentStack.spacing = MuunTheme.Spacing.xl
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    /// Title + subtitle, full width (prototype's ScreenHeader).
    private func makeHeader() -> UIView {
        let titleLabel = UILabel()
        titleLabel.font = MuunTheme.Font.Heading.h1
        titleLabel.textColor = MuunTheme.Color.Text.heading
        titleLabel.numberOfLines = 0
        titleLabel.text = L10n.OrderSummaryViewController.title

        let subtitleLabel = UILabel()
        subtitleLabel.font = MuunTheme.Font.Body.md
        subtitleLabel.textColor = MuunTheme.Color.Text.bodySecondary
        subtitleLabel.numberOfLines = 0
        subtitleLabel.text = L10n.OrderSummaryViewController.subtitle

        let textColumn = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textColumn.axis = .vertical
        textColumn.spacing = MuunTheme.Spacing.xs2
        return textColumn
    }

    private func makeSecurityCardRow(_ viewModel: OrderSummaryViewModel) -> UIView {
        let row = SecurityCardRowView(
            imageURL: viewModel.securityCardImageURL,
            providerName: viewModel.providerName,
            providerColor: viewModel.providerColor
        )
        row.addAction(
            UIAction { [weak self] _ in self?.delegate?.didTapSecurityCard() },
            for: .touchUpInside
        )
        return row
    }

    private func makeDeliveryPicker(options: [DeliveryMethodOptionViewModel]) -> UIView {
        let picker = DeliveryMethodPickerView(options: options, delegate: self)
        deliveryPicker = picker
        return picker
    }

    /// A plain view instead of `HairlineView`: that one defaults to the legacy palette and
    /// draws through `cgColor`, which doesn't re-resolve when dark mode changes.
    private func makeDivider() -> UIView {
        let divider = UIView()
        divider.backgroundColor = MuunTheme.Color.Border.primary
        divider.heightAnchor
            .constraint(equalToConstant: 1 / UIScreen.main.scale)
            .isActive = true
        return divider
    }

    private func makePriceDetailsTitle() -> UIView {
        let label = UILabel()
        label.text = L10n.OrderSummaryViewController.priceDetails
        label.font = MuunTheme.Font.Body.lgStrong
        label.textColor = MuunTheme.Color.Text.bodyPrimary
        return label
    }

    /// Multi-line "ship to" summary with an EDIT action back to the shipping form.
    private func makeShipToRow(_ viewModel: OrderSummaryViewModel) -> UIView {
        let shipToLabel = UILabel()
        shipToLabel.font = MuunTheme.Font.Body.md
        shipToLabel.textColor = MuunTheme.Color.Text.bodySecondary
        shipToLabel.numberOfLines = 0
        shipToLabel.text = viewModel.shipTo

        let editButton = UIButton(type: .system)
        editButton.titleLabel?.font = MuunTheme.Font.Body.md
        editButton.setTitle(L10n.OrderSummaryViewController.edit, for: .normal)
        editButton.setTitleColor(viewModel.providerColor, for: .normal)
        editButton.setContentHuggingPriority(.required, for: .horizontal)
        editButton.setContentCompressionResistancePriority(.required, for: .horizontal)
        editButton.addAction(
            UIAction { [weak self] _ in self?.delegate?.didTapEditShipping() },
            for: .touchUpInside
        )

        let row = UIStackView(arrangedSubviews: [shipToLabel, editButton])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = MuunTheme.Spacing.md
        return row
    }

    private func makePriceDetails() -> UIView {
        let stack = UIStackView(arrangedSubviews: [priceRow, shippingAndTaxesRow, makeTotalRow()])
        stack.axis = .vertical
        stack.spacing = MuunTheme.Spacing.xs
        priceDetailsView = stack
        return stack
    }

    /// "Total" plus the underlined currency unit — the tap target that flips
    /// the whole breakdown between fiat and BTC — and the total amount.
    private func makeTotalRow() -> UIView {
        let totalLabel = UILabel()
        totalLabel.font = MuunTheme.Font.Body.lg
        totalLabel.textColor = MuunTheme.Color.Text.bodySecondary
        totalLabel.text = L10n.OrderSummaryViewController.total
        totalLabel.setContentHuggingPriority(.required, for: .horizontal)
        totalLabel.setContentCompressionResistancePriority(.required, for: .horizontal)

        totalUnitButton.setContentHuggingPriority(.required, for: .horizontal)
        totalUnitButton.setContentCompressionResistancePriority(.required, for: .horizontal)

        totalValueLabel.font = MuunTheme.Font.Body.lg
        totalValueLabel.textColor = MuunTheme.Color.Text.bodyPrimary
        totalValueLabel.textAlignment = .right

        let row = UIStackView(arrangedSubviews: [totalLabel, totalUnitButton, totalValueLabel])
        row.axis = .horizontal
        row.alignment = .center
        row.spacing = MuunTheme.Spacing.xs2
        row.setCustomSpacing(MuunTheme.Spacing.md, after: totalUnitButton)
        return row
    }
}

// MARK: - DeliveryMethodPickerViewDelegate

extension OrderSummaryView: DeliveryMethodPickerViewDelegate {
    func didSelectDeliverySpeed(_ speed: DeliveryOption.Speed) {
        delegate?.didChangeDeliverySpeed(speed)
    }
}
