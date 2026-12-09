//
//  DeliveryMethodOptionView.swift
//  falcon
//
//  Created by Federico Jordán on 30/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

final class DeliveryMethodOptionView: UIControl {

    private(set) var viewModel: DeliveryMethodOptionViewModel
    private let radioView = RadioView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()

    init(viewModel: DeliveryMethodOptionViewModel) {
        self.viewModel = viewModel
        super.init(frame: .zero)
        setUp()
        configure(with: viewModel)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func configure(with viewModel: DeliveryMethodOptionViewModel) {
        let wasSelected = self.viewModel.isSelected
        self.viewModel = viewModel
        titleLabel.text = viewModel.title
        descriptionLabel.text = viewModel.subtitle
        radioView.setSelected(
            viewModel.isSelected,
            color: viewModel.providerColor,
            animated: wasSelected != viewModel.isSelected
        )
    }

    // MARK: - Setup

    private func setUp() {
        configureLabels()
        layoutContent()
        radioView.isHidden = !viewModel.isPickable
        isUserInteractionEnabled = viewModel.isPickable
    }

    private func configureLabels() {
        titleLabel.font = MuunTheme.Font.Body.mdStrong
        titleLabel.textColor = MuunTheme.Color.Text.bodyPrimary
        descriptionLabel.font = MuunTheme.Font.Body.md
        descriptionLabel.textColor = MuunTheme.Color.Text.bodySecondary
    }

    private func layoutContent() {
        let textStack = UIStackView(arrangedSubviews: [titleLabel, descriptionLabel])
        textStack.axis = .vertical
        textStack.spacing = MuunTheme.Spacing.xs2

        // Top-aligned: the 20pt radio next to the 16pt title's first line is
        // optically centered without extra constraints.
        let contentStack = UIStackView(arrangedSubviews: [radioView, textStack])
        contentStack.axis = .horizontal
        contentStack.alignment = .top
        contentStack.spacing = MuunTheme.Spacing.lg
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        // Let touches reach the control instead of being swallowed by the labels.
        contentStack.isUserInteractionEnabled = false

        addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: topAnchor),
            contentStack.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentStack.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentStack.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

/// Ring + dot radio indicator tinted with the provider color when selected.
private final class RadioView: UIView {

    private enum Constants {
        static let ringSize: CGFloat = 20
        static let dotSize: CGFloat = 8
        static let animationDuration: TimeInterval = 0.18
    }

    private let dotView = UIView()
    private var isSelected = false
    private var color: UIColor = .clear

    init() {
        super.init(frame: .zero)
        layer.cornerRadius = Constants.ringSize / 2
        layer.borderWidth = 2

        dotView.translatesAutoresizingMaskIntoConstraints = false
        dotView.layer.cornerRadius = Constants.dotSize / 2
        addSubview(dotView)

        NSLayoutConstraint.activate([
            widthAnchor.constraint(equalToConstant: Constants.ringSize),
            heightAnchor.constraint(equalToConstant: Constants.ringSize),
            dotView.widthAnchor.constraint(equalToConstant: Constants.dotSize),
            dotView.heightAnchor.constraint(equalToConstant: Constants.dotSize),
            dotView.centerXAnchor.constraint(equalTo: centerXAnchor),
            dotView.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func setSelected(_ isSelected: Bool, color: UIColor, animated: Bool) {
        self.isSelected = isSelected
        self.color = color
        applyRingColor()
        dotView.backgroundColor = color

        let changes = {
            self.dotView.alpha = isSelected ? 1 : 0
            self.dotView.transform = isSelected
                ? .identity
                : CGAffineTransform(scaleX: 0.4, y: 0.4)
        }
        guard animated else {
            changes()
            return
        }
        UIView.animate(
            withDuration: Constants.animationDuration,
            delay: 0,
            options: [.curveEaseOut],
            animations: changes
        )
    }

    private func applyRingColor() {
        let ringColor = isSelected ? color : MuunTheme.Color.Border.primary
        layer.borderColor = ringColor.cgColor
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        // CGColor doesn't auto-resolve for dark mode; re-apply.
        applyRingColor()
    }
}
