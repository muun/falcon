//
//  SecurityCardProviderPillBarItem.swift
//  falcon
//
//  Created by Federico Jordán on 07/09/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

/// Installs the provider pill as the right nav bar item of a view controller
/// and presents the provider info modal when the pill is tapped.
final class SecurityCardProviderPillBarItem {

    private weak var viewController: UIViewController?
    private weak var pill: SecurityCardProviderPillView?
    private let tapFeedback = UIImpactFeedbackGenerator(style: .medium)
    private var providerURL: URL?

    init(viewController: UIViewController) {
        self.viewController = viewController
    }

    func setUp(url: URL) {
        guard providerURL == nil, let viewController = viewController else { return }
        providerURL = url
        let pill = SecurityCardProviderPillView(url: url)
        pill.delegate = self
        self.pill = pill
        viewController.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: pill)
        tapFeedback.prepare()
    }
}

// MARK: - SecurityCardProviderPillViewDelegate

extension SecurityCardProviderPillBarItem: SecurityCardProviderPillViewDelegate {

    func securityCardProviderPillViewDidTap(_ view: SecurityCardProviderPillView) {
        guard let providerURL = providerURL,
              let pill = pill,
              let viewController = viewController else { return }
        tapFeedback.impactOccurred()
        tapFeedback.prepare()
        let modal = SecurityCardProviderInfoModal(providerURL: providerURL, sourceView: pill)
        viewController.present(modal, animated: true)
    }
}
