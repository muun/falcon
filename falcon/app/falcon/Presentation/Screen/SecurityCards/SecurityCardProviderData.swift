//
//  SecurityCardProviderData.swift
//  falcon
//
//  Copyright © 2026 muun. All rights reserved.
//

/// Client-side reference data for security card providers.
///
/// The libwallet marketplace endpoints don't carry the provider description
/// yet, so it is resolved here by UUID (mirrors Apollo's
/// `SecurityCardProviderData`).
///
/// TODO: the final UUIDs and copy are owned by product; these are placeholders
/// kept in sync with the Apollo implementation.
enum SecurityCardProviderData {

    static func description(for uuid: String) -> String {
        switch uuid {
        case "4b2f8a1d-7e3c-490b-a1f5-62d83e9c7b14":
            return L10n.SecurityCardProviderData.constellationsDescription
        case "9e2c6b4a-1f8d-473e-b9a5-c3d2e1f4a7b8":
            return L10n.SecurityCardProviderData.numbersDescription
        case "b3f5c1d8-4a72-4e9b-8c61-d3a9e2f4b7c0":
            return L10n.SecurityCardProviderData.planetsDescription
        default:
            return ""
        }
    }
}
