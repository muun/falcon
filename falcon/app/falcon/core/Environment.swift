//
//  Environment.swift
//
//  Created by Juan Pablo Civile on 30/05/2019.
//

import Foundation

public enum Environment: String, RawRepresentable {
    case debug
    case prod

    // If you change this constant, change it also in the push notification extension
    public static let current: Environment = .debug
}

extension Environment {

    // Filled in at build time by fastlane.
    public static let honeycombApiKey: String = ""
    public static let honeycombDataset: String = ""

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

    var legacyDocumentsLibwalletURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("libwallet", isDirectory: true)
    }

    public var libwalletDataDirectory: URL {
        if LibwalletMigrationHelper.isMigrated,
           let appGroupDir = LibwalletMigrationHelper.appGroupLibwalletURL {
            return appGroupDir
        }
        return legacyDocumentsLibwalletURL
    }

    public var libwalletSocketFile: URL {
#if targetEnvironment(simulator)
        // Here is something fun: OSX has a limit on the length of the path for a socket.
        // This limit is lower than the gigantic path to the .documentDirectory of the
        // simulator. So we have to use another path for the simulator.
        return URL(fileURLWithPath: "/tmp/wallet.sock")
#else
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent("wallet.sock", isDirectory: false)
#endif
    }

    // Worktree stacks publish their ports on a loopback alias instead of localhost.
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
