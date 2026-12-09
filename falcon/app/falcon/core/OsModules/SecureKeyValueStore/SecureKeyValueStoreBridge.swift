//
//  SecureKeyValueStoreBridge.swift
//  falcon
//

import Foundation
import Libwallet

/// Gomobile adapter over `SecureKeyValueStore`: only Go calls this. Typed
/// errors are flattened into status codes because gomobile cannot marshal
/// errors.
class SecureKeyValueStoreBridge: NSObject, App_provided_dataSecureKeyValueStoreProtocol {

    /// Go always passes non-nil arguments over the bridge, so a nil here is a
    /// broken contract on the gomobile boundary, not a storage failure. Logged
    /// at each guard directly: `Logger.log(error:)` documents that the caller
    /// must be exactly one frame outside the Logger for the Crashlytics trace.
    private enum ContractViolationError: Error {
        case securekvNilBridgeArgument
    }

    private let store: SecureKeyValueStore

    init(store: SecureKeyValueStore) {
        self.store = store
    }

    func put(_ key: String?, value: Data?) throws -> App_provided_dataSecureKvResponse {
        let response = App_provided_dataSecureKvResponse()
        guard var value else {
            Logger.log(error: MuunError(ContractViolationError.securekvNilBridgeArgument))
            response.statusCode = App_provided_dataSecureKvStatusStorageFailed
            return response
        }
        defer {
            // gomobile materialized `value` as a fresh copy for this call, so wiping
            // cannot touch a caller-owned buffer. Best-effort: Data may copy-on-write.
            Secret.wipe(&value)
        }
        guard let key else {
            Logger.log(error: MuunError(ContractViolationError.securekvNilBridgeArgument))
            response.statusCode = App_provided_dataSecureKvStatusStorageFailed
            return response
        }
        do {
            try store.put(key: key, value: value)
            response.statusCode = App_provided_dataSecureKvStatusOk
        } catch {
            response.statusCode = Self.statusCode(for: error)
        }
        return response
    }

    func get(_ key: String?) throws -> App_provided_dataSecureKvGetResponse {
        let response = App_provided_dataSecureKvGetResponse()
        guard let key else {
            Logger.log(error: MuunError(ContractViolationError.securekvNilBridgeArgument))
            response.statusCode = App_provided_dataSecureKvStatusStorageFailed
            return response
        }
        do {
            // The setter copies into Go-owned memory (gomobile proxy): the Secret
            // wipes our copy on exit and Go wipes its own.
            try store.get(key: key).withSecret { bytes in
                response.value = bytes
                response.statusCode = App_provided_dataSecureKvStatusOk
            }
        } catch {
            response.statusCode = Self.statusCode(for: error)
        }
        return response
    }

    func delete(_ key: String?) throws -> App_provided_dataSecureKvResponse {
        let response = App_provided_dataSecureKvResponse()
        guard let key else {
            Logger.log(error: MuunError(ContractViolationError.securekvNilBridgeArgument))
            response.statusCode = App_provided_dataSecureKvStatusStorageFailed
            return response
        }
        do {
            try store.delete(key: key)
            response.statusCode = App_provided_dataSecureKvStatusOk
        } catch {
            response.statusCode = Self.statusCode(for: error)
        }
        return response
    }

    func wipe() throws -> App_provided_dataSecureKvResponse {
        let response = App_provided_dataSecureKvResponse()
        store.wipe()
        response.statusCode = App_provided_dataSecureKvStatusOk
        return response
    }

    private static func statusCode(for error: Error) -> Int32 {
        guard let kind = (error as? MuunError)?.kind as? SecureKeyValueStoreError else {
            return App_provided_dataSecureKvStatusStorageFailed
        }
        switch kind {
        case .notFound:
            return App_provided_dataSecureKvStatusNotFound
        case .decryptionFailed:
            return App_provided_dataSecureKvStatusDecryptionFailed
        case .storageFailed:
            return App_provided_dataSecureKvStatusStorageFailed
        }
    }
}
