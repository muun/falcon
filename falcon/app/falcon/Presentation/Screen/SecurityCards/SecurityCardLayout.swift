//
//  SecurityCardLayout.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//

import UIKit

/// Layout constants shared by the views that draw a security card.
enum SecurityCardLayout {
    /// Design-agreed card aspect ratio (1.58:1, width:height), shared with Apollo.
    /// Used as a fixed height ratio since the card image loads asynchronously.
    static let heightToWidthRatio: CGFloat = 1 / 1.58
}
