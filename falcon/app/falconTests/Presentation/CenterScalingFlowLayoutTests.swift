//
//  CenterScalingFlowLayoutTests.swift
//  falconTests
//
//  Created by Federico Jordán on 23/09/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import XCTest
@testable import Muun

class CenterScalingFlowLayoutTests: MuunTestCase {

    private func makeLayout() -> CenterScalingFlowLayout {
        let layout = CenterScalingFlowLayout()
        layout.minimumLineSpacing = 32
        return layout
    }

    func testMaxItemHeightOnShortScreen() {
        let height = makeLayout().maxItemHeight(forPeek: 40, in: 400)

        XCTAssertEqual(height, 213.33, accuracy: 0.01)
    }

    func testMaxItemHeightOnRegularScreen() {
        let height = makeLayout().maxItemHeight(forPeek: 40, in: 560)

        XCTAssertEqual(height, 346.67, accuracy: 0.01)
    }

    func testMaxItemHeightIsNotPositiveWhenPeekDoesNotFit() {
        let height = makeLayout().maxItemHeight(forPeek: 200, in: 400)

        XCTAssertLessThanOrEqual(height, 0)
    }
}
