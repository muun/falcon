//
//  Environment.swift
//
//  Created by Juan Pablo Civile on 30/05/2019.
//

import Foundation

public enum Environment: String, RawRepresentable {
    case debug
    case prod

    // If you change this constant, change it also in the core pod
    public static let current: Environment = .debug
}

extension Environment {

    public var buildType: String {
        switch self {
        case .debug:
            return "debug"
        case .prod:
            return "release"
        }
    }

    public var houstonURL: String {
        switch self {
        case .debug:
            return "http://\(Self.getLocalhostByIp()):8080"
        case .prod:
            return "https://pub.api.muun.io/houston"
        }
    }

    var muunWebURL: String {
        switch self {
        case .debug:
            return "http://\(Self.getLocalhostByIp()):3000"
        case .prod:
            return "https://muun.com"
        }
    }

    var firebaseOptionsPath: String {
        let env = rawValue
        return Bundle.main.path(
            forResource: "GoogleService-Info-\(env)",
            ofType: "plist"
        )!
    }

    // Worktree stacks publish their ports on a loopback alias instead of localhost. Only the UI
    // test runner, which also compiles this file, gets MUUN_LOCAL_IP; the extension never does.
    public static func getLocalhostByIp() -> String {
        if let host = ProcessInfo.processInfo.environment["MUUN_LOCAL_IP"] {
            return host
        }
        // Read from muun-local-host.txt, written by tools/ios-assign-localhost-ip-for-debug.sh
        // on Debug builds.
        guard let file = Bundle.main.url(forResource: "muun-local-host", withExtension: "txt")
            else {
            return "localhost"
        }
        do {
            let host = try String(contentsOf: file, encoding: .utf8)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if host.isEmpty {
                return "localhost"
            }
            return host
        } catch {
            return "localhost"
        }
    }
}
