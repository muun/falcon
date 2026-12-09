//
//  SecurityCardNfcCopyProvider.swift
//  falcon
//
//  Created by Daniel Mankowski on 26/01/2026.
//  Copyright © 2026 muun. All rights reserved.
//

// Each NFC flow gets its own text. Pairing only has a debug screen today,
// so it shares the challenge's text until it gets a screen of its own.
enum SecurityCardNfcFlow {
    case challenge
    case pairing
}

struct SecurityCardTextProvider: NfcTextProvider {
    var flow: SecurityCardNfcFlow

    var startMessage: String {
        switch flow {
        case .challenge, .pairing:
            // Localize this text whith final version
            return "Hold your Security Card near the top of the iPhone (by the camera)."
        }
    }

    /// Shown while libwallet requests a new pairing challenge with the card already near.
    var refreshingPairingChallenge: String {
        // Localize this text with final version
        "Getting a new pairing challenge. Keep holding your card near the iPhone."
    }

    /// Shown next to the success checkmark as the sheet closes, once the card signed.
    var challengeSigned: String {
        // Localize this text with final version
        "Card signed. You can move it away from the iPhone."
    }

    var multipleTagsFound: String {
        // Localize this text with final version
        "Multiple NFC tags detected. Remove other cards and try again."
    }

    var notDetected: String {
        // Localize this text with final version
        "Card not detected. Move it slightly and try again."
    }
}
