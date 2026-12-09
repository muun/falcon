//
//  EnvironmetNet.swift
//  falcon
//
//  Created by Manu Herrera on 22/03/2019.
//  Copyright © 2019 muun. All rights reserved.
//

import Libwallet

extension Environment {
    public var network: LibwalletNetwork {
        switch self {
        case .debug:
            return LibwalletRegtest()!
        case .prod:
            return LibwalletMainnet()!
        }
    }
}
