//
//  PublicKeySetJson.swift
//  falcon
//
//  Created by Manu Herrera on 24/08/2018.
//  Copyright © 2018 muun. All rights reserved.
//

struct PublicKeySetJson: Codable {

    let basePublicKey: PublicKeyJson
    let baseCosigningPublicKey: PublicKeyJson?
    // Optional in PUT /user/public-key-set requests; always included in that endpoint's response.
    let lightningServerPublicKey: PublicKeyJson?
    let externalPublicKeyIndices: ExternalAddressesRecordJson?

}

struct PublicKeyJson: Codable {
    let key: String
    let path: String
}

struct ExternalAddressesRecordJson: Codable {
    let maxUsedIndex: Int
    let maxWatchingIndex: Int?
}

struct FeedbackJson: Codable {
    let content: String
    let type: FeedbackTypeJson
}

enum FeedbackTypeJson: String, RawRepresentable, Codable {
    case cloudRequest = "CLOUD_REQUEST"
    case support = "SUPPORT"
}
