//
//  FetchSecurityCardDetailAction.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//

import Foundation

struct SecurityCardDetail {
    let provider: Provider
    let card: Card

    struct Provider {
        let uuid: String
        let name: String
        let siteURL: URL
        let lightTheme: SecurityCardProviderTheme
        let darkTheme: SecurityCardProviderTheme
        let shippingCountryCode: String
        let minShippingTimeDays: Int
        let maxShippingTimeDays: Int
        let estimatedShippingPrice: CardPrice
        let cardPrice: CardPrice
    }

    struct Card {
        let uuid: String
        let sku: String
        let imageURL: String
        let hasStock: Bool
        let material: SecurityCardMaterial
    }
}

final class FetchSecurityCardDetailAction {

    private let walletService: WalletService

    init(walletService: WalletService) {
        self.walletService = walletService
    }

    func run(
        countryCode: String,
        cardUuid: String,
        completion: @escaping (Result<SecurityCardDetail, Error>) -> Void
    ) {
        walletService.fetchSecurityCardDetail(
            countryCode: countryCode,
            cardUuid: cardUuid,
            completion: completion
        )
    }
}
