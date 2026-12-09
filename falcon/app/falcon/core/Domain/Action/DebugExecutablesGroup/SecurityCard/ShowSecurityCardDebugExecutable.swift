//
//  ShowSecurityCardDebugExecutable.swift
//  falcon
//
//  Created by Daniel Mankowski on 18/11/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import Foundation

class ShowSecurityCardDebugExecutable: DebugExecutable {
    func execute(context: DebugMenuExecutableContext, completion: @escaping () -> Void) {
        context.showSecurityCardDebug()
        completion()
    }

    func getTitleForCell() -> String {
        return "Open security card debug screen"
    }
}
