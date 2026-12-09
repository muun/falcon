//
//  SecureKeyValueStoreError.swift
//  falcon
//

import Foundation

/// Raised when a `SecureKeyValueStore` operation fails, wrapped in `MuunError`.
enum SecureKeyValueStoreError: Error, ClassifiedError {

    // A missing key is a legitimate outcome, not a defect; every other case is
    // an actual storage failure worth surfacing for investigation.
    case notFound

    // Never produced on iOS today: there is no observable decryption-failed
    // state at this layer. Kept so the module taxonomy matches Apollo's.
    case decryptionFailed

    case storageFailed

    var classification: ErrorClassification {
        switch self {
        case .notFound:
            return .expected
        case .decryptionFailed, .storageFailed:
            return .unexpected
        }
    }
}
