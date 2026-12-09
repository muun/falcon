//
//  ShareEmergencyKitPage.swift
//  falconUITests
//
//  Created by Manu Herrera on 14/07/2020.
//  Copyright © 2020 muun. All rights reserved.
//

import Foundation
import XCTest

final class ShareEmergencyKitPage: UIElementPage<UIElements.Pages.EmergencyKit.SharePDF> {

    private lazy var saveManuallyView = otherElement(Root.saveManually)
    private lazy var confirmSave = SmallButtonViewPage(Root.confirm)

    init() {
        super.init(root: Root.root)
    }

    func savePDF() -> ActivateEmergencyKitPage {
        sleep(3) // Wait for the creation of the EK
        saveManuallyView.tap()
        confirmSave.mainButtonTap()

        // Tap Copy on the activity view controller by label: the share targets before it, like
        // Preview, move around as the simulator learns which ones get used.
        let copy = XCUIApplication().cells["Copy"]
        XCTAssert(copy.waitToExist(timeout: 3), "Copy is missing from the share sheet")
        copy.tap()

        return ActivateEmergencyKitPage()
    }

}
