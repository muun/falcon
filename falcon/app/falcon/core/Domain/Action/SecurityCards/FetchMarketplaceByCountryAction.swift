//
//  FetchMarketplaceByCountryAction.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//

import Foundation

struct MarketplaceSecurityCardProvider {
    let uuid: String
    let name: String
    let siteURL: URL
    let lightTheme: SecurityCardProviderTheme
    let darkTheme: SecurityCardProviderTheme
    let cards: [MarketplaceSecurityCard]
    let cardPrice: CardPrice
    let estimatedShippingPrice: CardPrice
}

struct MarketplaceSecurityCard {
    let uuid: String
    let sku: String
    let imageURL: String
    let hasStock: Bool
}

final class FetchMarketplaceByCountryAction {

    private let walletService: WalletService

    init(walletService: WalletService) {
        self.walletService = walletService
    }

    func run(
        countryCode: String,
        completion: @escaping (Result<[MarketplaceSecurityCardProvider], Error>) -> Void
    ) {
        walletService.fetchSecurityCardsMarketplace(
            countryCode: countryCode,
            completion: completion
        )
    }
}
