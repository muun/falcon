//
//  SecurityCardMarketplaceModels.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//
//  Shared domain models for the security cards marketplace screen-specific
//  endpoints. Display-only data not carried by the proto (provider
//  description) is resolved client-side by UUID in the presentation layer.

import Foundation

/// A price expressed both in its fiat currency and in satoshis, as returned by
/// libwallet. Satoshis come straight from the server so the fiat/BTC toggle
/// doesn't need a local exchange-rate conversion.
struct CardPrice: Equatable {
    let amount: Decimal
    let currencyCode: String
    let amountInSats: Int64
}

/// Per-mode theming for a provider, as raw ARGB-less hex color values.
/// Converted to `UIColor` in the presentation layer.
struct SecurityCardProviderTheme: Equatable {
    let primaryColorHex: UInt32
    let surfaceColorHex: UInt32
}

enum SecurityCardMaterial {
    case plastic
    case metal
    /// The server sent a value this app version doesn't know about.
    case unknown
}

enum SecurityCardSecureElement {
    case eal5
    case eal5Plus
    case eal6
    case eal6Plus
    /// The server sent a value this app version doesn't know about.
    case unknown
}

/// The backend-defined whitelists gating what the marketplace shows. libwallet
/// fails closed: until the app saves one, it shows no countries, providers or
/// cards.
struct MarketplaceControlPlane {

    /// The countries a provider ships to. A provider without a listing is
    /// deactivated.
    struct Listing {
        let providerUuid: String
        let countries: [String]
    }

    /// Whitelisted shipping countries (ISO 3166-1 alpha-2).
    let countries: [String]
    let listings: [Listing]
    /// Whitelisted card UUIDs.
    let cards: [String]
}
