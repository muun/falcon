//
//  Untitled.swift
//  falcon
//
//  Created by Juan Pablo Civile on 26/02/2025.
//  Copyright © 2025 muun. All rights reserved.
//

import Libwallet

class KeyProvider: NSObject, App_provided_dataKeyProviderProtocol {

    private let keysRepository: KeysRepository

    init(keysRepository: KeysRepository) {
        self.keysRepository = keysRepository
    }

    func fetchUserKeyPath(_ error: NSErrorPointer) -> String {
        do {
            return try keysRepository.getBasePrivateKeyPath()
        } catch let thrownError as NSError {
            error?.pointee = thrownError

            return ""
        }
    }

    func fetchUserPublicKey() throws -> App_provided_dataKeyData {
        let userKey = try keysRepository.getBasePublicKey()

        let keyData = App_provided_dataKeyData()
        keyData.serialized = userKey.toBase58()
        keyData.path = userKey.path
        return keyData
    }

    func fetchCosignerKey() throws -> App_provided_dataKeyData {
        let muunKey = try keysRepository.getCosigningKey()

        let keyData = App_provided_dataKeyData()
        keyData.serialized = muunKey.toBase58()
        keyData.path = muunKey.path
        return keyData
    }

    func fetchEncryptedCosignerPrivateKey(_ error: NSErrorPointer) -> String {
        do {
            let encryptedKey = try keysRepository.getMuunPrivateKey()

            return encryptedKey
        } catch let thrownError as NSError {
            error?.pointee = thrownError

            return ""
        }
    }

    func fetchMaxDerivedIndex() -> Int {
        return keysRepository.getMaxWatchingIndex()
    }

}
