//
//  Secret.swift
//  Muun
//

import Foundation

/// Capability handle over a single key in `SecureKeyValueStore`. Holds no
/// plaintext: the bytes are fetched fresh from the store inside `withSecret`
/// and zeroed as soon as the callback returns, whether it completes or throws.
/// Reusable: every call fetches again, so nothing lingers between calls.
///
/// Never convert the bytes to a `String` inside the callback: Swift `String`s
/// are immutable and cannot be cleared.
final class Secret {

    private let key: String
    private let fetchBytes: (String) throws -> Data

    init(key: String, fetchBytes: @escaping (String) throws -> Data) {
        self.key = key
        self.fetchBytes = fetchBytes
    }

    func withSecret(_ fn: (Data) throws -> Void) throws {
        var bytes = try fetchBytes(key)
        defer { Secret.wipe(&bytes) }
        try fn(bytes)
    }

    /// Overwrites the buffer with zeros. `memset_s` is used instead of
    /// `resetBytes`: a zeroing write to a buffer that is never read again is a
    /// dead store the optimizer is allowed to drop, and `memset_s` is the
    /// variant it must not elide. Apple uses it for key material in
    /// swift-crypto's `SecureBytes`.
    static func wipe(_ bytes: inout Data) {
        guard !bytes.isEmpty else { return }
        bytes.withUnsafeMutableBytes { _ = memset_s($0.baseAddress, $0.count, 0, $0.count) }
    }
}
