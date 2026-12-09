//
//  PinViewController.swift
//  falcon
//
//  Created by Manu Herrera on 14/08/2018.
//  Copyright © 2018 muun. All rights reserved.
//

import UIKit

protocol LockDelegate: AnyObject {
    func unlockApp()
    func logOut()
}

enum PinLength {
    /// Older installs or migrations may still have 4 digit PINs stored.
    static let legacy: Int = 4

    /// New PIN length for choose and repeat flows.
    static let current: Int = 6
}

class PinViewController: MUViewController {

    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var hintLabel: UILabel!

    @IBOutlet private weak var pinView: PinView!
    @IBOutlet private weak var keyboardView: KeyboardView!
    @IBOutlet private weak var backButton: UIButton!

    private var uiTestLabel: UILabel! // This label is only used for ui tests purposes

    private let notification =
        UINotificationFeedbackGenerator() // This is used to notify success or error to the user
    private var currentPin = ""
    private var state: PinPresenterState
    private var isExistingUser = true
    private weak var appLockDelegate: LockDelegate?
    private var biometricsStatusProvider: BiometricsStatusProvider = .init()

    fileprivate lazy var presenter = instancePresenter(
        PinPresenter.init,
        delegate: self,
        state: state
    )

    override var screenLoggingName: String {
        return "pin_\(state.loggingName())"
    }

    private var pinLength: Int = PinLength.legacy

    init(
        state: PinPresenterState,
        isExistingUser: Bool = true,
        lockDelegate: LockDelegate? = nil,
    ) {
        self.state = state
        self.isExistingUser = isExistingUser
        self.appLockDelegate = lockDelegate

        super.init(nibName: "PinViewController", bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        navigationController!.setNavigationBarHidden(true, animated: true)

        presenter.setUp(isExistingUser: isExistingUser)

        additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        configurePinLength()
        setUpView()
        makeViewTestable()
    }

    private func configurePinLength() {
        switch state {
        case .choosePin, .repeatPin:
            self.pinLength = PinLength.current
        case .locked:
             self.pinLength = presenter.getPinLength()
        }
    }

    fileprivate func setUpView() {
        setUpLabels()
        setUpKeyboard()
        setUpPinView()
        setLabelsText(title: state.pinTitle(), description: state.pinDescription())
        setUpUiTestLabel()

        animateView()
        setupBiometricsButton()

        let isLocked = (state == .locked)
        if isLocked, presenter.getBiometricIdStatus() {
            requestBiometrics()
        }
    }

    private func requestBiometrics() {
        // TODO: refactor this
        // 1 - View should not decide that it is necessary to ask for biometrics. That is a
        // presenter responsability.
        // 2 - The responsibility of validating access lies with the lock manager, as it serves
        // as the access validator for PIN cases.
        biometricsStatusProvider.requestAuthentication(completion: {
            self.presenter.onUserUnlockedAppSuccessfullyWithBiometrics()
            self.unlockSuccessful(authMethod: .biometrics)
        }, failure: {
            self.presenter.onBiometricsAuthFailed()
        })
    }

    private func setupBiometricsButton() {
        guard state == .locked else { return }

        let biometricsStatus = biometricsStatusProvider.biometricsStatus()
        keyboardView.setupBiometrics(status: biometricsStatus)
    }

    fileprivate func setUpUiTestLabel() {
        #if DEBUG
        if ProcessInfo().arguments.contains("testMode") {
            uiTestLabel = UILabel()
            uiTestLabel.style = .description
            uiTestLabel.text = presenter.getGcmToken()

            uiTestLabel.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(uiTestLabel)
            NSLayoutConstraint.activate([
                uiTestLabel.topAnchor.constraint(equalTo: hintLabel.bottomAnchor, constant: 12),
                uiTestLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
            ])
        }
        #endif
    }

    fileprivate func setUpKeyboard() {
        keyboardView.delegate = self
        keyboardView.isEraseEnabled = false
    }

    fileprivate func setUpPinView() {
        pinView.delegate = self
        pinView.alpha = 0

        pinView.setUp(length: pinLength)
    }

    fileprivate func setUpLabels() {
        titleLabel.textColor = Asset.Colors.title.color
        titleLabel.font = Constant.Fonts.system(size: .h1)
        titleLabel.alpha = 0

        descriptionLabel.textColor = Asset.Colors.muunGrayDark.color
        descriptionLabel.font = Constant.Fonts.description
        descriptionLabel.alpha = 0

        hintLabel.textColor = Asset.Colors.muunGrayDark.color
        hintLabel.font = Constant.Fonts.system(size: .helper)
    }

    fileprivate func setLabelsText(title: String, description: String, hint: String = "") {
        titleLabel.text = title
        descriptionLabel.text = description
        hintLabel.text = hint
    }

    fileprivate func animateView() {
        titleLabel.animate(direction: .topToBottom, duration: .short) {
            self.descriptionLabel.animate(direction: .topToBottom, duration: .short)
            self.pinView.animate(direction: .topToBottom, duration: .short, delay: .short)
        }
    }

    fileprivate func pushToSync() {
        let vc = SyncViewController(existingUser: self.isExistingUser)
        navigationController!.pushViewController(vc, animated: true)
    }

    @IBAction fileprivate func backButtonPressed(_ sender: Any) {
        backButton.isHidden = true

        pinView.clearInput()
        pinView.filledPins = 0

        currentPin = ""

        presenter.resetChoose()
        state = .choosePin

        setLabelsText(title: state.pinTitle(), description: state.pinDescription())
    }

}

extension PinViewController: KeyboardViewDelegate {

    func onNumberPressed(number: String) {

        if pinView.filledPins < pinLength {
            pinView.colorNextPin()
            currentPin.append(number)
        }

        if pinView.filledPins == pinLength {
            presenter.pinFinished(pin: currentPin)
        }

    }

    func onErasePressed() {
        currentPin = String(currentPin.dropLast())

        pinView.erasePin()
    }

    func onBiometricsPressed() {
        requestBiometrics()
    }

}

extension PinViewController: PinViewDelegate {

    func animationStarted() {
        keyboardView.isEnabled = false
        keyboardView.isEraseEnabled = false
    }

    func animationEnded() {
        pinView.filledPins = 0
        currentPin = ""

        keyboardView.isEnabled = true
    }

    func setDelete(enabled: Bool) {
        keyboardView.isEraseEnabled = enabled
    }

}

extension PinViewController: PinPresenterDelegate {

    enum PinTypeParam: String {
        case correct
        case incorrect
        case created
        case did_not_match
    }

    func unlockSuccessful(authMethod: AuthMethod) {
        if let lockDelegate = self.appLockDelegate {
            logEvent(
                "pin",
                parameters: [
                    "type": PinTypeParam.correct.rawValue,
                    "auth_method": authMethod.getName()
                ]
            )
            pinView.pinValidationFeedback(isValid: true)
            notification.notificationOccurred(.success)

            lockDelegate.unlockApp()
        }
    }

    func unlockUnsuccessful(attemptsLeft: Int?, isUnrecoverableUser: Bool) {
        logEvent("pin", parameters: ["type": PinTypeParam.incorrect.rawValue])
        pinView.pinValidationFeedback(isValid: false)
        notification.notificationOccurred(.error)

        let bold = L10n.PinViewController.s4

        if isUnrecoverableUser {
            hintLabel.attributedText = bold
                .attributedForDescription(alignment: .center)
                .set(bold: bold, color: Asset.Colors.muunRed.color)
        } else if let attemptsLeft = attemptsLeft {
            displayAttemptsLeftHint(attemptsLeft: attemptsLeft)
        } else {
            hintLabel.text = ""
        }
    }

    func displayAttemptsLeftHint(attemptsLeft: Int) {
        let bold = L10n.PinViewController.s4
        let errorString = L10n.PinViewController.s5("\(attemptsLeft)")
        hintLabel.attributedText = errorString
            .attributedForDescription(alignment: .center)
            .set(bold: bold, color: Asset.Colors.muunRed.color)
            .set(bold: "\(attemptsLeft)", color: Asset.Colors.muunGrayDark.color)
    }

    func noMoreAttempts() {
        if let lockDelegate = self.appLockDelegate {
            lockDelegate.logOut()
        }
    }

    func unlockFailed() {
        // TODO: offer a way out instead of a generic error: a logout for recoverable users and
        // a bug report for unrecoverable ones.
        // Runs the failure feedback so the keypad is cleared once it ends.
        pinView.pinValidationFeedback(isValid: false)
        notification.notificationOccurred(.error)

        let message = L10n.BasePresenter.s2
        hintLabel.attributedText = message
            .attributedForDescription(alignment: .center)
            .set(bold: message, color: Asset.Colors.muunRed.color)
    }

    func pinRepeated(isValid: Bool) {
        pinView.pinValidationFeedback(isValid: isValid)

        let feedback: UINotificationFeedbackGenerator.FeedbackType = isValid
            ? .success
            : .error

        notification.notificationOccurred(feedback)

        let hintText = isValid
            ? ""
            : L10n.PinViewController.s6

        hintLabel.text = hintText

        if isValid {
            // requestAuthentication can be async, so block the UI in the meantime to avoid bugs
            self.view.isUserInteractionEnabled = false

            logEvent("pin", parameters: ["type": PinTypeParam.created.rawValue])

            biometricsStatusProvider.requestAuthentication(completion: {
                self.presenter.setBiometricIdStatus(true)
                self.pushToSync()
            }, failure: {
                self.presenter.setBiometricIdStatus(false)
                self.pushToSync()
            })
        } else {
            logEvent("pin", parameters: ["type": PinTypeParam.did_not_match.rawValue])
        }
    }

    func pinChosen() {
        logScreen("pin_repeat")
        pinView.clearInput()

        state = .repeatPin
        setLabelsText(title: state.pinTitle(), description: state.pinDescription())
        backButton.isHidden = false
    }

}

extension PinViewController: UITestablePage {
    typealias UIElementType = UIElements.Pages.PinPage

    func makeViewTestable() {
        makeViewTestable(view, using: .root)
        makeViewTestable(keyboardView, using: .keyboardView)
        makeViewTestable(hintLabel, using: .hintLabel)
        #if DEBUG
        if ProcessInfo().arguments.contains("testMode") {
            makeViewTestable(uiTestLabel, using: .gcmTokenLabel)
        }
        #endif
    }
}
