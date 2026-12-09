//
//  PublicKeySetJson.swift
//  falcon
//
//  Created by Manu Herrera on 24/08/2018.
//  Copyright © 2018 muun. All rights reserved.
//

struct PublicKeySet {

    let basePublicKey: WalletPublicKey
    let baseCosigningPublicKey: WalletPublicKey?
    let lightningServerPublicKey: WalletPublicKey?
    let externalPublicKeyIndices: ExternalAddressesRecord?

    /// Builds the key set returned by Houston in the PUT /user/public-key-set response.
    init(
        basePublicKey: WalletPublicKey,
        baseCosigningPublicKey: WalletPublicKey?,
        lightningServerPublicKey: WalletPublicKey?,
        externalPublicKeyIndices: ExternalAddressesRecord?
    ) {
        self.basePublicKey = basePublicKey
        self.baseCosigningPublicKey = baseCosigningPublicKey
        self.lightningServerPublicKey = lightningServerPublicKey
        self.externalPublicKeyIndices = externalPublicKeyIndices
    }

    /// Builds the PUT /user/public-key-set request, sending only the user's base public key.
    init(basePublicKey: WalletPublicKey) {
        self.init(
            basePublicKey: basePublicKey,
            baseCosigningPublicKey: nil,
            lightningServerPublicKey: nil,
            externalPublicKeyIndices: nil
        )
    }
}

struct ExternalAddressesRecord {
    let maxUsedIndex: Int
    let maxWatchingIndex: Int?
}
