//
//  SecurityCardDisplay.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//
//  Presentation-layer display helpers that turn the security cards domain
//  enums / raw values into localized, user-facing strings.

import Foundation

extension SecurityCardMaterial {

    var displayName: String {
        switch self {
        case .plastic:
            return L10n.SecurityCards.materialPlastic
        case .metal:
            return L10n.SecurityCards.materialMetal
        case .unknown:
            return L10n.SecurityCards.specUnknown
        }
    }
}

extension SecurityCardSecureElement {

    var displayName: String {
        switch self {
        case .eal5:
            return L10n.SecurityCards.secureElementEal5
        case .eal5Plus:
            return L10n.SecurityCards.secureElementEal5Plus
        case .eal6:
            return L10n.SecurityCards.secureElementEal6
        case .eal6Plus:
            return L10n.SecurityCards.secureElementEal6Plus
        case .unknown:
            return L10n.SecurityCards.specUnknown
        }
    }
}

enum SecurityCardShippingFormatter {

    static func deliveryDays(min: Int, max: Int) -> String {
        L10n.SecurityCards.deliveryDaysRange(String(min), String(max))
    }

    static func shipsFrom(countryCode: String) -> String {
        Country.from(code: countryCode)?.name ?? countryCode
    }
}
