//
//  SecurityCardGroup.swift
//  falcon
//
//  Created by Daniel Mankowski on 18/11/2026.
//  Copyright © 2026 muun. All rights reserved.
//

class SecurityCardGroup: BaseDebugExecutablesGroup {
    init() {
        super.init(
            category: "Security card",
            executables: [
                ShowSecurityCardDebugExecutable()
            ]
        )
    }
}
