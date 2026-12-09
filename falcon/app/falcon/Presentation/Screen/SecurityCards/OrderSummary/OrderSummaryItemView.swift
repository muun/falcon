//
//  OrderSummaryItemView.swift
//  falcon
//
//  Created by Federico Jordán on 30/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

/// A flat label/value row used in the price details section. The value fills the
/// remaining width, right-aligned.
final class OrderSummaryItemView: UIView {

    private let labelView = UILabel()
    private let valueView = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setUp()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(label: String, value: String) {
        labelView.text = label
        valueView.text = value
    }

    private func setUp() {
        labelView.font = MuunTheme.Font.Body.md
        labelView.textColor = MuunTheme.Color.Text.bodySecondary
        labelView.setContentHuggingPriority(.required, for: .horizontal)
        labelView.setContentCompressionResistancePriority(.required, for: .horizontal)

        valueView.font = MuunTheme.Font.Body.md
        valueView.textColor = MuunTheme.Color.Text.bodyPrimary
        valueView.textAlignment = .right
        valueView.numberOfLines = 0
        valueView.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let stack = UIStackView(arrangedSubviews: [labelView, valueView])
        stack.axis = .horizontal
        stack.distribution = .fill
        stack.alignment = .center
        stack.spacing = MuunTheme.Spacing.md
        stack.translatesAutoresizingMaskIntoConstraints = false

        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
