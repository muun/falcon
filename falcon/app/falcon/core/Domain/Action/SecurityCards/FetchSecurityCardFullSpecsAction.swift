//
//  FetchSecurityCardFullSpecsAction.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//

import Foundation

struct SecurityCardFullSpecs {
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
    }

    struct Card {
        let uuid: String
        let sku: String
        let imageURL: String
        let hasStock: Bool
        let widthMm: Float
        let heightMm: Float
        let material: SecurityCardMaterial
        let thicknessMm: Float
        let weightGrams: Float
        let secureElement: SecurityCardSecureElement
    }
}

final class FetchSecurityCardFullSpecsAction {

    private let walletService: WalletService

    init(walletService: WalletService) {
        self.walletService = walletService
    }

    func run(
        countryCode: String,
        cardUuid: String,
        completion: @escaping (Result<SecurityCardFullSpecs, Error>) -> Void
    ) {
        walletService.fetchSecurityCardFullSpecs(
            countryCode: countryCode,
            cardUuid: cardUuid,
            completion: completion
        )
    }
}
