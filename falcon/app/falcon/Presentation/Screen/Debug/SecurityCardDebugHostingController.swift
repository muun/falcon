//
//  SecurityCardDebugHostingController.swift
//  falcon
//
//  Created by Daniel Mankowski on 18/11/2026.
//  Copyright © 2026 muun. All rights reserved.
//

import SwiftUI
import UIKit

/// Hosts the security card debug screen in the debug menu's navigation controller, which hides its
/// bar. The screen shows the bar for its title and its way back, and hides it again on leaving.
final class SecurityCardDebugHostingController: UIHostingController<SecurityCardDebugView> {

    init() {
        super.init(rootView: SecurityCardDebugView())
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
}
