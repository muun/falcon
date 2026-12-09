//
//  SecureKeyValueStore.swift
//  falcon
//

import Foundation

/// Native core over the legacy keychain: knows nothing about gomobile.
class SecureKeyValueStore {

    // TODO: KeychainRepository is legacy and is going to be migrated
    // in a future modernization.
    private let keychainRepository: KeychainRepository

    init(keychainRepository: KeychainRepository) {
        self.keychainRepository = keychainRepository
    }

    func put(key: String, value: Data) throws {
        do {
            try keychainRepository.store(value, at: key)
        } catch {
            Logger.log(error: error)
            throw MuunError(SecureKeyValueStoreError.storageFailed)
        }
    }

    func get(key: String) -> Secret {
        return Secret(key: key, fetchBytes: fetchBytes)
    }

    func delete(key: String) throws {
        do {
            try keychainRepository.deleteChecked(key)
        } catch {
            Logger.log(error: error)
            throw MuunError(SecureKeyValueStoreError.storageFailed)
        }
    }

    func wipe() {
        // KeychainRepository.wipe() is void; SecItemDelete failures are logged
        // internally, so there is no observable failure path here.
        keychainRepository.wipe()
    }

    private func fetchBytes(key: String) throws -> Data {
        do {
            return try keychainRepository.getData(key)
        } catch let error as MuunError
            where error.kind as? SecureStorage.Errors == .itemNotFound {
            throw MuunError(SecureKeyValueStoreError.notFound)
        } catch {
            Logger.log(error: error)
            throw MuunError(SecureKeyValueStoreError.storageFailed)
        }
    }
}
