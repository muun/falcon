//
//  SecurityCardTapErrorEvent.swift
//  falcon
//
//  Created by acrespo on 27/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

struct SecurityCardTapErrorEvent: AnalyticsEvent {

    var name: String { "e_security_card_tap_error" }

    var parameters: [String: AnalyticsValue]? {
        var parameters: [String: AnalyticsValue] = [:]
        parameters["code"] = code
        parameters["message"] = message
        parameters["card_firmware_version"] = firmwareVersion
        return parameters
    }

    // libwallet's error code, nil when the error didn't come from libwallet.
    var code: Int64?
    var message: String?
    // The firmware of the tapped card, nil when the card failed before naming it.
    var firmwareVersion: String?
}
