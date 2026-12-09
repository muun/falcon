//
//  SessionProvider.swift
//  falcon
//
//  Created by Tobias Brandy on 27/09/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Libwallet

class SessionProvider: NSObject, App_provided_dataSessionProviderProtocol {

    private let sessionActions: SessionActions

    init(sessionActions: SessionActions) {
        self.sessionActions = sessionActions
    }

    func isLogged(in loggedIn: UnsafeMutablePointer<ObjCBool>?) throws {
        loggedIn?.pointee = ObjCBool(sessionActions.isLoggedIn())
    }

    func getUser() throws -> App_provided_dataSessionUserResponse {
        let response = App_provided_dataSessionUserResponse()
        guard let user = sessionActions.getUser() else {
            return response
        }

        let sessionUser = App_provided_dataSessionUser()
        sessionUser.houstonID = Int64(user.id)
        response.user = sessionUser
        return response
    }
}
