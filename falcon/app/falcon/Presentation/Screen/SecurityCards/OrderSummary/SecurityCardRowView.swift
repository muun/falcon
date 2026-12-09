//
//  SecurityCardRowView.swift
//  falcon
//
//  Created by Federico Jordán on 11/09/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

/// Card thumbnail + name row with a disclosure chevron, tappable to open the full specs.
final class SecurityCardRowView: UIControl {

    private enum Constants {
        static let cardImageWidth: CGFloat = 78
    }

    init(imageURL: String, providerName: String, providerColor: UIColor) {
        super.init(frame: .zero)
        setUp(imageURL: imageURL, providerName: providerName, providerColor: providerColor)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    private func setUp(imageURL: String, providerName: String, providerColor: UIColor) {
        let cardImageView = MuunImageView()
        cardImageView.downloadImage(link: imageURL)
        cardImageView.contentMode = .scaleAspectFit
        NSLayoutConstraint.activate([
            cardImageView.widthAnchor.constraint(equalToConstant: Constants.cardImageWidth),
            cardImageView.heightAnchor.constraint(
                equalTo: cardImageView.widthAnchor,
                multiplier: SecurityCardLayout.heightToWidthRatio
            )
        ])

        let titleLabel = UILabel()
        titleLabel.font = MuunTheme.Font.Body.md
        titleLabel.textColor = MuunTheme.Color.Text.bodyPrimary
        titleLabel.text = L10n.OrderSummaryViewController.securityCard

        let subtitleLabel = UILabel()
        subtitleLabel.font = MuunTheme.Font.Body.sm
        subtitleLabel.textColor = MuunTheme.Color.Text.bodySecondary
        subtitleLabel.text = L10n.OrderSummaryViewController.byProvider(providerName)

        let textColumn = UIStackView(arrangedSubviews: [titleLabel, subtitleLabel])
        textColumn.axis = .vertical
        textColumn.spacing = MuunTheme.Spacing.xs3
        textColumn.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let chevron = UIImageView(image: UIImage(
            systemName: "chevron.right",
            withConfiguration: UIImage.SymbolConfiguration(pointSize: 14, weight: .semibold)
        ))
        chevron.tintColor = providerColor
        chevron.setContentHuggingPriority(.required, for: .horizontal)
        chevron.setContentCompressionResistancePriority(.required, for: .horizontal)

        let rowStack = UIStackView(arrangedSubviews: [cardImageView, textColumn, chevron])
        rowStack.axis = .horizontal
        rowStack.alignment = .center
        rowStack.spacing = MuunTheme.Spacing.sm
        rowStack.setCustomSpacing(MuunTheme.Spacing.md, after: textColumn)
        rowStack.translatesAutoresizingMaskIntoConstraints = false
        // Let touches reach the control instead of being swallowed by the subviews.
        rowStack.isUserInteractionEnabled = false

        addSubview(rowStack)
        NSLayoutConstraint.activate([
            rowStack.topAnchor.constraint(equalTo: topAnchor),
            rowStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            rowStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            rowStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
