//
//  SecurityCardPairProgress.swift
//  falcon
//
//  Created by Daniel Mankowski on 18/11/2026.
//  Copyright © 2026 muun. All rights reserved.
//

/// A step of a security card pairing, in the order libwallet reports them.
enum SecurityCardPairProgress {
    /// No fresh pairing challenge was stored, so libwallet is requesting a new one before the tap.
    case refreshingChallenge
    /// The card signed the challenge and no longer needs to stay near the phone.
    case challengeSigned
    /// Houston verified the card's response and paired it.
    case completed(isKnownProvider: Bool, isCardAlreadyUsed: Bool)
}
