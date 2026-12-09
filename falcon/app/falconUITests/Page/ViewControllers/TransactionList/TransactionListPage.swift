//
//  TransactionListPage.swift
//  falconUITests
//
//  Created by Federico Bond on 08/12/2020.
//  Copyright © 2020 muun. All rights reserved.
//

import XCTest

final class TransactionListPage: UIElementPage<UIElements.Pages.TransactionListPage> {

    private lazy var tableView = table(.tableView)

    /// One query: listing the cells and reading each identifier costs a query per cell.
    var operationCount: Int {
        let operation = NSPredicate(
            format: "identifier CONTAINS %@", UIElements.Cells.OperationCellPage.root.rawValue
        )
        return tableView.cells.matching(operation).count
    }

    /// Pending operations show their status before the description, settled ones show none.
    var hasPendingOperations: Bool {
        let pending = NSPredicate(format: "label BEGINSWITH %@", L10n.OperationFormatter.s4)
        return tableView.staticTexts.matching(pending).count > 0
    }

    init() {
        super.init(root: Root.root)
    }

    func assertOperationsCount(equalTo count: Int) {
        _ = tableView.waitToExist(timeout: 4)
        XCTAssertEqual(operationCount, count)
    }

}
