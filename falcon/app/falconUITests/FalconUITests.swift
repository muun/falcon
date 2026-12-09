//
//  FalconUITests.swift
//  FalconUITests
//
//  Created by Manu Herrera on 07/02/2019.
//  Copyright © 2019 muun. All rights reserved.
//

import XCTest
@testable import Muun

class FalconUITests: XCTestCase {

    let app = XCUIApplication()
    var createWalletTests: CreateWalletTests!
    var securityCenterTests: SecurityCenterTests!

    let genericPassword = "MuunRulesTheWorld"
    let genericPin = "111111"

    var isNotificationsPermissionAvailable: Bool?

    override func setUp() {
        continueAfterFailure = false
        createWalletTests = CreateWalletTests()
        securityCenterTests = SecurityCenterTests()

        // Assertions expect en_US number formatting, whatever the simulator region is
        app.launchArguments = ["testMode", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]
        // xcodebuild only forwards TEST_RUNNER_-prefixed variables to the runner, so a worktree
        // run sets TEST_RUNNER_MUUN_LOCAL_IP (or MUUN_LOCAL_IP in the xctestrun's environment).
        if let localIp = ProcessInfo.processInfo.environment["MUUN_LOCAL_IP"] {
            app.launchEnvironment["MUUN_LOCAL_IP"] = localIp
        }
        app.launch()

        // Clear the clipboard
        UIPasteboard.general.items = []
    }

    func back() {
        if app.navigationBars.count == 0 {
            app.buttons.matching(identifier: "nav_back").element.tap()
        } else {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        }
    }

    func addSection(_ name: String) {
        print(name)
        XCTContext.runActivity(named: name, block: { _ in })
    }

    func createUser(utxos: [Decimal] = []) -> HomePage {
        let homePage = createWalletTests.createWallet()
        if !utxos.isEmpty {
            let address = homePage.getAddress()
            backTo(page: homePage)
            homePage.wait()
            sendTo(address, in: homePage, utxos: utxos)
        }

        return homePage
    }

    func createRecoverableUser(utxos: [Decimal] = []) -> (homePage: HomePage,
                                                          email: String,
                                                          password: String,
                                                          recoveryCode: [String]) {
        let homePage = createUser(utxos: utxos)

        let (email, password, rc) = securityCenterTests.fullSecuritySetup(in: homePage)

        return (homePage, email, password, rc)
    }

    func createRecoverableUser(utxos: [Decimal] = []) -> (homePage: HomePage,
                                                          email: String,
                                                          password: String) {
        let homePage = createUser(utxos: utxos)

        let (email, password) = securityCenterTests.setUpEmailAndPassword(in: homePage)

        return (homePage, email, password)
    }

    private func sendTo(_ address: String, in homePage: HomePage, utxos: [Decimal]) {

        XCTAssert(!address.isEmpty, "expected address to be non-empty")

        let transactionsPage = homePage.openOperationsList()
        // Pre generate to make sure regtest has funds to send
        TestLapp.generate(blocks: 10)
        for utxo in utxos {
            TestLapp.send(to: address, amount: utxo)
        }

        waitUntil(condition: { transactionsPage.operationCount == utxos.count },
                  timeout: 60, description: "waiting for \(utxos.count) incoming operations")

        backTo(page: homePage)
    }

    func backTo(page: Page) {
        // Check before going back: waiting for a page that isn't there yet costs the full timeout.
        while !page.element.exists {
            back()
            _ = page.element.waitToExist(timeout: 4)
        }
    }

    func waitForOperations(count: Int, home: HomePage, timeout: TimeInterval = 30) {
        let transactionsPage = home.openOperationsList()

        waitUntil(condition: { () -> Bool in
            transactionsPage.operationCount == count
        }, timeout: timeout, description: "waiting for \(count) operations")

        backTo(page: home)
    }

    func waitForSettledOperations(home: HomePage, timeout: TimeInterval = 60) {
        let transactionsPage = home.openOperationsList()

        // The list stays hidden until the operations load, so wait for them before trusting it.
        waitUntil(condition: {
            transactionsPage.operationCount > 0 && !transactionsPage.hasPendingOperations
        }, timeout: timeout, description: "waiting for operations to settle")

        backTo(page: home)
    }

    func waitUntil(condition: @escaping () -> Bool, timeout: TimeInterval = 30, description: String) {
        let start = Date()

        print(description)
        while Date().timeIntervalSince(start) < timeout {
            Thread.sleep(forTimeInterval: 0.05)
            if condition() {
                return
            }
        }

        XCTFail("waited for condition \(description)")
    }

    func allowNotifications(_ enabled: Bool = true) {
        addUIInterruptionMonitor(withDescription: "Notification Dialog") { (alert) -> Bool in
            self.isNotificationsPermissionAvailable = enabled
            let alertButton = enabled
                ? alert.buttons["Allow"]
                : alert.buttons["Don't Allow"]
            if alertButton.exists {
                alertButton.tap()
                return true
            }
            self.app.tap()
            return false
        }

        if isNotificationsPermissionAvailable == nil {
            app.tap()
        }
    }

    override func tearDown() {
        super.tearDown()

        securityCenterTests = nil
    }
}
