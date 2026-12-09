//
//  FetchSecurityCardsCountriesAction.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//

final class FetchSecurityCardsCountriesAction {

    private let walletService: WalletService

    init(walletService: WalletService) {
        self.walletService = walletService
    }

    /// Fetches the countries the security cards marketplace ships to and resolves
    /// each code into a displayable `Country` (name + flag), sorted alphabetically.
    /// Codes without reference data are dropped since they can't be rendered.
    func run(completion: @escaping (Result<[Country], Error>) -> Void) {
        walletService.fetchSecurityCardsCountries { result in
            completion(result.map { codes in
                codes
                    .compactMap { Country.from(code: $0) }
                    .sorted { $0.name < $1.name }
            })
        }
    }
}
