//
//  SecurityCardsCTA.swift
//  falcon
//
//  Created by Federico Jordán on 02/09/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

/// Shared styling for the security cards CTA buttons.
enum SecurityCardsCTA {

    static let height: CGFloat = 50

    enum Style {
        /// White title over a background the caller tints (e.g. the provider color).
        case primary
        /// Theme secondary surface and text.
        case secondary
    }

    static func configuration(style: Style) -> UIButton.Configuration {
        var config = UIButton.Configuration.filled()
        config.cornerStyle = .fixed
        config
            .titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = Constant.Fonts.system(size: .desc, weight: .semibold)
            return outgoing
        }
        switch style {
        case .primary:
            config.baseForegroundColor = .white
            // Pre-dates the design system corner radius token.
            config.background.cornerRadius = 8
        case .secondary:
            config.baseBackgroundColor = MuunTheme.Component.Button.secondary
            config.baseForegroundColor = MuunTheme.Component.Button.textSecondary
            config.background.cornerRadius = MuunTheme.Component.Button.cornerRadius
        }
        return config
    }
}
