//
//  XCUIElement+Extension.swift
//  falconUITests
//
//  Created by Juan Pablo Civile on 10/09/2019.
//  Copyright © 2019 muun. All rights reserved.
//

import Foundation
import XCTest
import UIKit

extension XCUIElement {

    var displayed: Bool {
        guard self.exists && !frame.isEmpty else {
            return false
        }
        return XCUIApplication().windows.element(boundBy: 0).frame.contains(frame)
    }

    var focused: Bool {
        return (self.value(forKey: "hasKeyboardFocus") as? Bool) ?? false
    }

    /// waitForExistence checks once a second, even when the element is already there.
    func waitToExist(timeout: TimeInterval) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while !exists {
            if Date() >= deadline {
                return false
            }
            Thread.sleep(forTimeInterval: 0.1)
        }
        return true
    }
}
