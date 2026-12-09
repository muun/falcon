//
//  CountrySelectorPresenter.swift
//  falcon
//
//  Created by Federico Jordán on 06/03/2026.
//  Copyright © 2026 muun. All rights reserved.
//

protocol CountrySelectorPresenterDelegate: BasePresenterDelegate {
    func update(countries: [Country])
}

final class CountrySelectorPresenter<Delegate: CountrySelectorPresenterDelegate>:
    BasePresenter<Delegate> {

    private let fetchCountriesAction: FetchSecurityCardsCountriesAction = resolve()

    private var allCountries: [Country] = []
    private var currentSearch: String = ""

    func loadData() {
        fetchCountriesAction.run { [weak self] result in
            guard let self = self else { return }
            switch result {
            case .success(let countries):
                self.allCountries = countries
                self.applyFilter()
            case .failure(let error):
                self.handleError(error)
            }
        }
    }

    func filter(searchText: String) {
        currentSearch = searchText
        applyFilter()
    }

    private func applyFilter() {
        if currentSearch.isEmpty {
            delegate.update(countries: allCountries)
        } else {
            delegate.update(countries: allCountries.filter {
                $0.name.localizedCaseInsensitiveContains(currentSearch) ||
                $0.code.localizedCaseInsensitiveContains(currentSearch)
            })
        }
    }
}
