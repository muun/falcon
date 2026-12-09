//
//  SecurityCardSignSuccessEvent.swift
//  falcon
//
//  Created by acrespo on 27/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

struct SecurityCardSignSuccessEvent: AnalyticsEvent {

    var name: String { "e_security_card_sign_success" }

    var parameters: [String: AnalyticsValue]? {
        [
            "card_firmware_version": firmwareVersion
        ]
    }

    var firmwareVersion: String
}
