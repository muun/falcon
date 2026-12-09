//
//  PinPage.swift
//  falconUITests
//
//  Created by Manu Herrera on 08/02/2019.
//  Copyright © 2019 muun. All rights reserved.
//

import Foundation
import XCTest

final class PinPage: UIElementPage<UIElements.Pages.PinPage> {

    private(set) lazy var keyboardView = KeyboardViewPage(Root.keyboardView)
    private(set) lazy var hintLabel = label(.hintLabel)
    private(set) lazy var gcmTokenlabel = label(.gcmTokenLabel)

    init() {
        super.init(root: Root.root)
    }

    func tapErase() {
        keyboardView.tapErase()
    }

    func enterPin(_ pin: String) {
        for number in pin {
            keyboardView.tap(number: Int(String(describing: number))!)
        }
    }

    func createPinAndAdvance(_ pin: String) -> HomePage {
        print("GCM TOKEN: \(gcmTokenlabel.label)")

        enterPin(pin)
        waitForRepeatStage()
        enterPin(pin)

        let homePage = HomePage()
        // Give it some time for all the initial sync calls
        homePage.wait(30)

        return homePage
    }

    func waitForRepeatStage() {
        XCTAssert(
            Page.app.staticTexts[L10n.PinPresenter.s2].waitToExist(timeout: 4),
            "Pin screen didn't ask to repeat the pin"
        )
    }

    func isInLockModeAndPresent() -> Bool {
        return Page.app.staticTexts[L10n.PinPresenter.s3].waitToExist(timeout: 1)
    }

    func isDisplayingInvalidPinHint() -> Bool {
        return Page.app.staticTexts[L10n.PinViewController.s4].waitToExist(timeout: 1)
    }

    func isDisplayingAttemptsLeftHint(numberOfAttempts: Int) -> Bool {
        return Page.app.staticTexts[L10n.PinViewController.s5("\(numberOfAttempts)")]
            .waitToExist(timeout: 1)
    }
}
