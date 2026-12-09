//
//  SecureKeyValueStoreRepository.swift
//  falcon
//

import Foundation

class SecureKeyValueStoreRepository {

    private let store: SecureKeyValueStore

    init(store: SecureKeyValueStore) {
        self.store = store
    }

    func put(key: String, value: Data) throws {
        try store.put(key: key, value: value)
    }

    func get(key: String) -> Secret {
        return store.get(key: key)
    }

    func delete(key: String) throws {
        try store.delete(key: key)
    }

    func wipe() {
        store.wipe()
    }
}
