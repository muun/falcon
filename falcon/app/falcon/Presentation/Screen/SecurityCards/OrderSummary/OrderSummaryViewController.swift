//
//  OrderSummaryViewController.swift
//  falcon
//
//  Created by Federico Jordán on 30/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

final class OrderSummaryViewController: MUViewController {

    private enum Constants {
        static let haloHeightPadding: CGFloat = 40
        static let ctaButtonHeight: CGFloat = 50
        static let ctaButtonCornerRadius: CGFloat = 8
    }

    private var presenter: OrderSummaryPresenter<OrderSummaryViewController>!

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let haloView = SecurityCardGradientHaloView()
    private let summaryView = OrderSummaryView()
    private let ctaButton = UIButton(type: .system)
    private let topFadeMask = ScrollViewTopFadeMask()
    private var haloHeightConstraint: NSLayoutConstraint!
    private var contentMinHeightConstraint: NSLayoutConstraint!
    private lazy var providerPillBarItem = SecurityCardProviderPillBarItem(viewController: self)

    override var screenLoggingName: String { "security_cards_order_summary" }

    init(countryCode: String, cardUuid: String, shippingValues: ShippingFormValues) {
        super.init(nibName: nil, bundle: nil)
        presenter = OrderSummaryPresenter(
            delegate: self,
            state: .init(
                countryCode: countryCode,
                cardUuid: cardUuid,
                shippingValues: shippingValues
            )
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    override func viewDidLoad() {
        super.viewDidLoad()
        // The title lives in the content header; the nav bar shows none.
        navigationItem.largeTitleDisplayMode = .never
        summaryView.delegate = self
        setupHaloView()
        setupScrollView()
        setupCTAButton()
        setupContent()
        presenter.load()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        additionalSafeAreaInsets = .zero
        setupTransparentNavBar()
        presenter.setUp()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        presenter.tearDown()
        restoreNavBar()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        haloHeightConstraint.constant = view.bounds.width / 2 + Constants.haloHeightPadding
        topFadeMask.updateMask()
        updateContentMinHeight()
    }

    /// Auto Layout can't reference adjustedContentInset (nav bar), so the
    /// visible-height correction is applied by hand on every layout pass.
    private func updateContentMinHeight() {
        let insets = scrollView.adjustedContentInset
        let constant = -(insets.top + insets.bottom)
        if contentMinHeightConstraint.constant != constant {
            contentMinHeightConstraint.constant = constant
        }
    }

    // MARK: - Layout

    private func setupHaloView() {
        haloView.translatesAutoresizingMaskIntoConstraints = false
        haloView.isUserInteractionEnabled = false
        view.addSubview(haloView)

        haloHeightConstraint = haloView.heightAnchor.constraint(equalToConstant: 0)

        NSLayoutConstraint.activate([
            haloView.topAnchor.constraint(equalTo: view.topAnchor),
            haloView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            haloView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            haloHeightConstraint
        ])
    }

    private func setupScrollView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        topFadeMask.attach(to: scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])

        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)

        // Fills the viewport on tall screens so the CTA anchors to the bottom;
        // taller-than-viewport content scrolls as usual. The constant discounts
        // the scroll insets and is kept in sync in updateContentMinHeight().
        contentMinHeightConstraint = contentView.heightAnchor.constraint(
            greaterThanOrEqualTo: scrollView.frameLayoutGuide.heightAnchor
        )

        NSLayoutConstraint.activate([
            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor
                .constraint(equalTo: scrollView.contentLayoutGuide.leadingAnchor),
            contentView.trailingAnchor
                .constraint(equalTo: scrollView.contentLayoutGuide.trailingAnchor),
            contentView.bottomAnchor
                .constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),
            contentMinHeightConstraint
        ])
    }

    private func setupContent() {
        summaryView.translatesAutoresizingMaskIntoConstraints = false
        ctaButton.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(summaryView)
        contentView.addSubview(ctaButton)

        NSLayoutConstraint.activate([
            summaryView.topAnchor.constraint(
                equalTo: contentView.safeAreaLayoutGuide.topAnchor,
                constant: MuunTheme.Spacing.sm
            ),
            summaryView.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: MuunTheme.Spacing.xl
            ),
            summaryView.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -MuunTheme.Spacing.xl
            ),

            // The CTA scrolls with the content and sits below everything. The
            // gap above it absorbs any extra height when the content stretches
            // to fill the viewport, pushing the button down. A preferred-size
            // equality here would backfire: the summary's rows have no
            // intrinsic height, so the solver would rather stretch them for
            // free than leave this gap over its minimum.
            ctaButton.topAnchor.constraint(
                greaterThanOrEqualTo: summaryView.bottomAnchor,
                constant: MuunTheme.Spacing.xl3
            ),
            ctaButton.leadingAnchor.constraint(
                equalTo: contentView.leadingAnchor,
                constant: MuunTheme.Spacing.xl
            ),
            ctaButton.trailingAnchor.constraint(
                equalTo: contentView.trailingAnchor,
                constant: -MuunTheme.Spacing.xl
            ),
            ctaButton.heightAnchor.constraint(equalToConstant: Constants.ctaButtonHeight),
            ctaButton.bottomAnchor.constraint(
                equalTo: contentView.bottomAnchor,
                constant: -MuunTheme.Spacing.xl3
            )
        ])
    }

    private func setupCTAButton() {
        ctaButton.titleLabel?.font = MuunTheme.Font.Body.mdStrong
        ctaButton.setTitle(L10n.OrderSummaryViewController.goToPayment, for: .normal)
        ctaButton.setTitleColor(MuunTheme.Color.Text.onActionPrimary, for: .normal)
        ctaButton.layer.cornerRadius = Constants.ctaButtonCornerRadius
        ctaButton.addTarget(self, action: #selector(didTapCTA), for: .touchUpInside)
        // The payment sheet needs the fetched detail; enabled once onLoad fires.
        ctaButton.isEnabled = false
    }

    // MARK: - Actions

    @objc private func didTapCTA() {
        let sheet = PayWithMuunViewController(
            providerName: presenter.providerName,
            currencyCode: presenter.currencyCode,
            orderTotal: presenter.orderTotal
        )
        present(sheet, animated: true)
    }
}

// MARK: - OrderSummaryPresenterDelegate

extension OrderSummaryViewController: OrderSummaryPresenterDelegate {

    func onLoad(_ viewModel: OrderSummaryViewModel) {
        haloView.configure(
            haloColor: viewModel.providerColor,
            backgroundColor: MuunTheme.Color.Surface.background
        )
        ctaButton.backgroundColor = viewModel.providerColor
        ctaButton.isEnabled = true
        summaryView.configure(with: viewModel)
        if let url = viewModel.providerUrl {
            providerPillBarItem.setUp(url: url)
        }
    }

    func onChange(
        selectedSpeed: DeliveryOption.Speed,
        breakdown: OrderSummaryViewModel.BreakdownViewModel
    ) {
        summaryView.updateSelection(selectedSpeed)
        summaryView.configureBreakdown(breakdown, animated: true)
    }
}

// MARK: - OrderSummaryViewDelegate

extension OrderSummaryViewController: OrderSummaryViewDelegate {

    func didChangeDeliverySpeed(_ speed: DeliveryOption.Speed) {
        presenter.didChangeDeliverySpeed(speed)
    }

    func didTapCurrencyToggle() {
        presenter.didTapCurrencyToggle()
    }

    func didTapSecurityCard() {
        let fullSpecs = SecurityCardFullSpecsViewController(
            countryCode: presenter.countryCode,
            cardUuid: presenter.cardUuid
        )
        navigationController?.pushViewController(fullSpecs, animated: true)
    }

    func didTapEditShipping() {
        navigationController?.popViewController(animated: true)
    }
}
