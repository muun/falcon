//
//  Environment+Extension.swift
//  falcon
//
//  Created by Juan Pablo Civile on 31/05/2019.
//  Copyright © 2019 muun. All rights reserved.
//

import Foundation

extension Environment {
    var firebaseOptionsPath: String {
        let env = rawValue
        return Bundle.main.path(
            forResource: "GoogleService-Info-\(env)",
            ofType: "plist"
        )!
    }

    public var txExplorer: String {
        switch self {
        case .debug:
            return "http://totally-explorer/tx/"
        case .prod:
            return "https://mempool.space/tx/"
        }
    }

    public var addressExplorer: String {
        switch self {
        case .debug:
            return "http://totally-explorer/address/"
        case .prod:
            return "https://mempool.space/address/"
        }
    }

    public  var nodeExplorer: String {
        switch self {
        case .debug:
            return "http://totally-1ml/node/"
        case .prod:
            return "https://1ml.com/node/"
        }
    }
}
