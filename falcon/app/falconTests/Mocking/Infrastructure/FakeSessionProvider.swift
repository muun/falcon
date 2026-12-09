//
//  FakeSessionProvider.swift
//  falconTests
//
//  Created by Tobias Brandy on 06/10/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Libwallet

class FakeSessionProvider: NSObject, App_provided_dataSessionProviderProtocol {

    var loggedIn = true

    func isLogged(in result: UnsafeMutablePointer<ObjCBool>?) throws {
        result?.pointee = ObjCBool(loggedIn)
    }

    func getUser() throws -> App_provided_dataSessionUserResponse {
        return App_provided_dataSessionUserResponse()
    }
}
