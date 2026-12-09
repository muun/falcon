//
//  MarketplaceEmptyView.swift
//  falcon
//
//  Created by Federico Jordán on 26/08/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

protocol MarketplaceEmptyViewDelegate: AnyObject {
    func emptyViewDidTapChooseCountry()
    func emptyViewDidTapContactUs()
}

/// Shown in the marketplace when no provider ships to the selected country.
final class MarketplaceEmptyView: UIView {

    private enum Constants {
        static let iconSize: CGFloat = 120
    }

    private weak var delegate: MarketplaceEmptyViewDelegate?

    private let iconView = UIImageView()
    private let messageLabel = UILabel()
    private let contactUsLabel = UILabel()
    private let chooseCountryButton = UIButton(type: .system)

    init(delegate: MarketplaceEmptyViewDelegate) {
        self.delegate = delegate
        super.init(frame: .zero)
        setupView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(countryName: String) {
        messageLabel.text = L10n.MarketplaceViewController.emptyMessage(countryName)
    }

    private func setupView() {
        setupChooseCountryButton()
        setupCenteredContent()
    }

    private func setupCenteredContent() {
        iconView.image = UIImage(systemName: "nosign")
        iconView.tintColor = MuunTheme.Color.Text.bodySecondary
        iconView.contentMode = .scaleAspectFit

        messageLabel.font = MuunTheme.Font.Body.lg
        messageLabel.textColor = MuunTheme.Color.Text.bodyPrimary
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 0

        let addYourVoice = L10n.MarketplaceViewController.emptyAddYourVoice
        contactUsLabel.attributedText = L10n.MarketplaceViewController.emptyContactUs(addYourVoice)
            .set(font: MuunTheme.Font.Body.lg, alignment: .center)
            .set(underline: addYourVoice, color: MuunTheme.Color.Text.bodyPrimary)
        contactUsLabel.textColor = MuunTheme.Color.Text.bodyPrimary
        contactUsLabel.numberOfLines = 0
        contactUsLabel.isUserInteractionEnabled = true
        contactUsLabel.addGestureRecognizer(
            UITapGestureRecognizer(target: self, action: #selector(didTapContactUs(_:)))
        )

        let stackView = UIStackView(arrangedSubviews: [iconView, messageLabel, contactUsLabel])
        stackView.axis = .vertical
        stackView.alignment = .fill
        stackView.setCustomSpacing(MuunTheme.Spacing.md, after: iconView)
        stackView.setCustomSpacing(MuunTheme.Spacing.sm, after: messageLabel)
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        NSLayoutConstraint.activate([
            iconView.heightAnchor.constraint(equalToConstant: Constants.iconSize),

            stackView.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: MuunTheme.Spacing.md
            ),
            stackView.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -MuunTheme.Spacing.md
            )
        ])

        // Center the content between the top and the button, mirroring the
        // prototype's flexible centered block above the pinned button.
        let centerGuide = UILayoutGuide()
        addLayoutGuide(centerGuide)
        NSLayoutConstraint.activate([
            centerGuide.topAnchor.constraint(equalTo: topAnchor),
            centerGuide.bottomAnchor.constraint(equalTo: chooseCountryButton.topAnchor),
            stackView.centerYAnchor.constraint(equalTo: centerGuide.centerYAnchor)
        ])
    }

    private func setupChooseCountryButton() {
        var config = SecurityCardsCTA.configuration(style: .secondary)
        config.title = L10n.MarketplaceViewController.emptyChooseCountry.uppercased()
        chooseCountryButton.configuration = config
        chooseCountryButton.addTarget(
            self,
            action: #selector(didTapChooseCountry),
            for: .touchUpInside
        )
        chooseCountryButton.translatesAutoresizingMaskIntoConstraints = false
        addSubview(chooseCountryButton)

        NSLayoutConstraint.activate([
            chooseCountryButton.leadingAnchor.constraint(
                equalTo: leadingAnchor,
                constant: MuunTheme.Spacing.md
            ),
            chooseCountryButton.trailingAnchor.constraint(
                equalTo: trailingAnchor,
                constant: -MuunTheme.Spacing.md
            ),
            chooseCountryButton.bottomAnchor.constraint(equalTo: bottomAnchor),
            chooseCountryButton.heightAnchor.constraint(
                equalToConstant: SecurityCardsCTA.height
            )
        ])
    }

    // Actions

    @objc
    private func didTapChooseCountry() {
        delegate?.emptyViewDidTapChooseCountry()
    }

    @objc
    private func didTapContactUs(_ recognizer: UITapGestureRecognizer) {
        let addYourVoice = L10n.MarketplaceViewController.emptyAddYourVoice
        guard recognizer.hasUserTapped(
            text: addYourVoice,
            in: contactUsLabel,
            labelText: L10n.MarketplaceViewController.emptyContactUs(addYourVoice)
        ) else { return }
        delegate?.emptyViewDidTapContactUs()
    }
}
