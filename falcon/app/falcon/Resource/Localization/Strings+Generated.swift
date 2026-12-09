// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
internal enum L10n {
  internal enum ActionCardView {
    /// Presentation/Component/ActionCard/ActionCardView.swift
    internal static let s1 = L10n.tr("Localizable", "ActionCardView.s1", fallback: "Skipped")
  }
  internal enum ActivateEmergencyKitView {
    /// Enter the 6-digit verification code located in the top-right corner of the document, just to ensure everything went right.
    internal static let activationDescription = L10n.tr("Localizable", "ActivateEmergencyKitView.activationDescription", fallback: "Enter the 6-digit verification code located in the top-right corner of the document, just to ensure everything went right.")
    /// 6-digit verification code
    internal static let boldDescription = L10n.tr("Localizable", "ActivateEmergencyKitView.boldDescription", fallback: "6-digit verification code")
    /// This is an old code. Check your latest Emergency Kit (your code starts with %@)
    internal static func oldCodeError(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ActivateEmergencyKitView.oldCodeError", String(describing: p1), fallback: "This is an old code. Check your latest Emergency Kit (your code starts with %@)")
    }
    /// This is an old code.
    internal static let oldCodeErrorRed = L10n.tr("Localizable", "ActivateEmergencyKitView.oldCodeErrorRed", fallback: "This is an old code.")
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Activate/ActivateEmergencyKitView.swift
    internal static let s1 = L10n.tr("Localizable", "ActivateEmergencyKitView.s1", fallback: "Verify your Emergency Kit")
    /// Verification code
    internal static let s4 = L10n.tr("Localizable", "ActivateEmergencyKitView.s4", fallback: "Verification code")
    /// Can't find it?
    internal static let s6 = L10n.tr("Localizable", "ActivateEmergencyKitView.s6", fallback: "Can't find it?")
    /// Wrong code
    internal static let s8 = L10n.tr("Localizable", "ActivateEmergencyKitView.s8", fallback: "Wrong code")
  }
  internal enum ActivateEmergencyKitViewController {
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Activate/ActivateEmergencyKitViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ActivateEmergencyKitViewController.s1", fallback: "Emergency Kit")
  }
  internal enum AddressTypeOptionView {
    /// Presentation/Component/Receive/OnChain/AddressTypeOptionView.swift
    internal static let label = L10n.tr("Localizable", "AddressTypeOptionView.label", fallback: "Address type")
    /// Legacy
    internal static let legacy = L10n.tr("Localizable", "AddressTypeOptionView.legacy", fallback: "Legacy")
    /// The most widely accepted address type. Use it only when a service labels your Segwit addresses as invalid.
    internal static let legacyDescription = L10n.tr("Localizable", "AddressTypeOptionView.legacyDescription", fallback: "The most widely accepted address type. Use it only when a service labels your Segwit addresses as invalid.")
    /// Segwit
    internal static let segwit = L10n.tr("Localizable", "AddressTypeOptionView.segwit", fallback: "Segwit")
    /// A relatively new address type, already widely accepted. It creates lighter transactions and saves you money on future network fees.
    internal static let segwitDescription = L10n.tr("Localizable", "AddressTypeOptionView.segwitDescription", fallback: "A relatively new address type, already widely accepted. It creates lighter transactions and saves you money on future network fees.")
    /// Taproot
    internal static let taproot = L10n.tr("Localizable", "AddressTypeOptionView.taproot", fallback: "Taproot")
    /// Activates in ~%@ hours.
    internal static func taprootActivation(_ p1: Any) -> String {
      return L10n.tr("Localizable", "AddressTypeOptionView.taprootActivation", String(describing: p1), fallback: "Activates in ~%@ hours.")
    }
    /// The newest and most powerful address type. Many services are not yet compatible and may label it as invalid.
    internal static let taprootDescription = L10n.tr("Localizable", "AddressTypeOptionView.taprootDescription", fallback: "The newest and most powerful address type. Many services are not yet compatible and may label it as invalid.")
  }
  internal enum AddressTypeSelectViewController {
    /// Presentation/Screen/Receive/AddressTypeSelectViewController.swift
    internal static let title = L10n.tr("Localizable", "AddressTypeSelectViewController.title", fallback: "Choose your address type")
  }
  internal enum AmountOptionView {
    /// Add +
    internal static let addButton = L10n.tr("Localizable", "AmountOptionView.addButton", fallback: "Add +")
    /// Presentation/Component/Receive/AmountOptionView.swift
    internal static let label = L10n.tr("Localizable", "AmountOptionView.label", fallback: "Amount")
  }
  internal enum ApiMigrationsViewController {
    /// Please retry.
    internal static let failedAlertMessage = L10n.tr("Localizable", "ApiMigrationsViewController.failedAlertMessage", fallback: "Please retry.")
    /// Retry
    internal static let failedAlertRetry = L10n.tr("Localizable", "ApiMigrationsViewController.failedAlertRetry", fallback: "Retry")
    /// Error loading wallet
    internal static let failedAlertTitle = L10n.tr("Localizable", "ApiMigrationsViewController.failedAlertTitle", fallback: "Error loading wallet")
    /// Presentation/Screen/ApiMigrations/ApiMigrationsViewController.swift
    internal static let loading = L10n.tr("Localizable", "ApiMigrationsViewController.loading", fallback: "Loading your wallet")
  }
  internal enum AppDelegate {
    /// Security
    internal static let securityTab = L10n.tr("Localizable", "AppDelegate.securityTab", fallback: "Security")
    /// Settings
    internal static let settingsTab = L10n.tr("Localizable", "AppDelegate.settingsTab", fallback: "Settings")
    /// AppDelegate
    internal static let walletTab = L10n.tr("Localizable", "AppDelegate.walletTab", fallback: "Wallet")
  }
  internal enum BalanceView {
    /// Presentation/Screen/BalanceView.swift
    internal static let hiddenBalance = L10n.tr("Localizable", "BalanceView.hiddenBalance", fallback: "﹡﹡﹡")
    /// Tap to reveal balance
    internal static let tapToRevealBalance = L10n.tr("Localizable", "BalanceView.tapToRevealBalance", fallback: "Tap to reveal balance")
  }
  internal enum BasePresenter {
    /// Presentation/Screen/Base/BasePresenter.swift
    internal static let s1 = L10n.tr("Localizable", "BasePresenter.s1", fallback: "Please try again")
    /// An error ocurred
    internal static let s2 = L10n.tr("Localizable", "BasePresenter.s2", fallback: "An error ocurred")
    /// Can't connect to Muun's server
    internal static let s3 = L10n.tr("Localizable", "BasePresenter.s3", fallback: "Can't connect to Muun's server")
    /// Your phone's secure storage has been corrupted or compromised. For security reasons, Muun has logged out. Please contact support@muun.com for help.
    internal static let s6 = L10n.tr("Localizable", "BasePresenter.s6", fallback: "Your phone's secure storage has been corrupted or compromised. For security reasons, Muun has logged out. Please contact support@muun.com for help.")
  }
  internal enum BitcoinUnitPickerViewController {
    /// Presentation/Screen/Settings/CurrencyPicker/BitcoinUnitPicker/BitcoinUnitPickerViewController.swift
    internal static let s1 = L10n.tr("Localizable", "BitcoinUnitPickerViewController.s1", fallback: "Bitcoin Unit")
  }
  internal enum BuyDetailsViewController {
    /// +%@ shipping & taxes
    internal static func additionalCosts(_ p1: Any) -> String {
      return L10n.tr("Localizable", "BuyDetailsViewController.additionalCosts", String(describing: p1), fallback: "+%@ shipping & taxes")
    }
    /// Delivery time
    internal static let deliveryTime = L10n.tr("Localizable", "BuyDetailsViewController.deliveryTime", fallback: "Delivery time")
    /// GO TO %@
    internal static func goTo(_ p1: Any) -> String {
      return L10n.tr("Localizable", "BuyDetailsViewController.goTo", String(describing: p1), fallback: "GO TO %@")
    }
    /// BuyDetails
    internal static let material = L10n.tr("Localizable", "BuyDetailsViewController.material", fallback: "Material")
    /// See full specs
    internal static let seeFullSpecs = L10n.tr("Localizable", "BuyDetailsViewController.seeFullSpecs", fallback: "See full specs")
    /// Ships from
    internal static let shipsFrom = L10n.tr("Localizable", "BuyDetailsViewController.shipsFrom", fallback: "Ships from")
    /// Trusted because %@.
    internal static func trustedBecause(_ p1: Any) -> String {
      return L10n.tr("Localizable", "BuyDetailsViewController.trustedBecause", String(describing: p1), fallback: "Trusted because %@.")
    }
  }
  internal enum CameraPermissionView {
    /// Presentation/Component/CameraPermission/CameraPermissionView.swift
    internal static let s1 = L10n.tr("Localizable", "CameraPermissionView.s1", fallback: "ENABLE CAMERA")
  }
  internal enum ChangePasswordEnterCurrentView {
    /// Presentation/Screen/Settings/ChangePassword/EnterCurrent/ChangePasswordEnterCurrentView.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordEnterCurrentView.s1", fallback: "Enter your password")
    /// Current password
    internal static let s2 = L10n.tr("Localizable", "ChangePasswordEnterCurrentView.s2", fallback: "Current password")
    /// At least 8 characters long
    internal static let s3 = L10n.tr("Localizable", "ChangePasswordEnterCurrentView.s3", fallback: "At least 8 characters long")
    /// CONFIRM CURRENT PASSWORD
    internal static let s4 = L10n.tr("Localizable", "ChangePasswordEnterCurrentView.s4", fallback: "CONFIRM CURRENT PASSWORD")
    /// I FORGOT MY PASSWORD
    internal static let s5 = L10n.tr("Localizable", "ChangePasswordEnterCurrentView.s5", fallback: "I FORGOT MY PASSWORD")
    /// Invalid password
    internal static let s6 = L10n.tr("Localizable", "ChangePasswordEnterCurrentView.s6", fallback: "Invalid password")
    /// Verify you own this wallet.
    internal static let s7 = L10n.tr("Localizable", "ChangePasswordEnterCurrentView.s7", fallback: "Verify you own this wallet.")
  }
  internal enum ChangePasswordEnterCurrentViewController {
    /// Presentation/Screen/Settings/ChangePassword/EnterCurrent/ChangePasswordEnterCurrentViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordEnterCurrentViewController.s1", fallback: "Change password")
  }
  internal enum ChangePasswordEnterNewView {
    /// Presentation/Screen/Settings/ChangePassword/EnterNew/ChangePasswordEnterNewView.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordEnterNewView.s1", fallback: "Create your new password")
    /// Your new password must be different from your previous password.
    internal static let s2 = L10n.tr("Localizable", "ChangePasswordEnterNewView.s2", fallback: "Your new password must be different from your previous password.")
    /// New password
    internal static let s3 = L10n.tr("Localizable", "ChangePasswordEnterNewView.s3", fallback: "New password")
    /// At least 8 characters long
    internal static let s4 = L10n.tr("Localizable", "ChangePasswordEnterNewView.s4", fallback: "At least 8 characters long")
    /// Passwords must match
    internal static let s6 = L10n.tr("Localizable", "ChangePasswordEnterNewView.s6", fallback: "Passwords must match")
    /// CONFIRM NEW PASSWORD
    internal static let s7 = L10n.tr("Localizable", "ChangePasswordEnterNewView.s7", fallback: "CONFIRM NEW PASSWORD")
    /// I understand that my previous password is no longer valid.
    internal static let s8 = L10n.tr("Localizable", "ChangePasswordEnterNewView.s8", fallback: "I understand that my previous password is no longer valid.")
  }
  internal enum ChangePasswordEnterNewViewController {
    /// Presentation/Screen/Settings/ChangePassword/EnterNew/ChangePasswordEnterNewViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordEnterNewViewController.s1", fallback: "Change password")
    /// Abort change password?
    internal static let s2 = L10n.tr("Localizable", "ChangePasswordEnterNewViewController.s2", fallback: "Abort change password?")
    /// Your new password won't work unless you finish.
    internal static let s3 = L10n.tr("Localizable", "ChangePasswordEnterNewViewController.s3", fallback: "Your new password won't work unless you finish.")
    /// Cancel
    internal static let s4 = L10n.tr("Localizable", "ChangePasswordEnterNewViewController.s4", fallback: "Cancel")
    /// Abort
    internal static let s5 = L10n.tr("Localizable", "ChangePasswordEnterNewViewController.s5", fallback: "Abort")
  }
  internal enum ChangePasswordEnterRecoveryCodeView {
    /// Presentation/Screen/Settings/ChangePassword/EnterRecoveryCode/ChangePasswordEnterRecoveryCodeView.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordEnterRecoveryCodeView.s1", fallback: "CONFIRM RECOVERY CODE")
    /// Enter your recovery code
    internal static let s2 = L10n.tr("Localizable", "ChangePasswordEnterRecoveryCodeView.s2", fallback: "Enter your recovery code")
    /// Wrong Recovery Code. Please try again.
    internal static let s3 = L10n.tr("Localizable", "ChangePasswordEnterRecoveryCodeView.s3", fallback: "Wrong Recovery Code. Please try again.")
  }
  internal enum ChangePasswordEnterRecoveryCodeViewController {
    /// Presentation/Screen/Settings/ChangePassword/EnterRecoveryCode/ChangePasswordEnterRecoveryCodeViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordEnterRecoveryCodeViewController.s1", fallback: "Change password")
  }
  internal enum ChangePasswordPrimingView {
    /// Presentation/Screen/Settings/ChangePassword/Priming/ChangePasswordPrimingView.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordPrimingView.s1", fallback: "START PASSWORD CHANGE")
    /// Change your password
    internal static let s2 = L10n.tr("Localizable", "ChangePasswordPrimingView.s2", fallback: "Change your password")
    /// Your password is used for security. To change it, you need access to your email and your current password or Recovery Code.
    internal static let s3 = L10n.tr("Localizable", "ChangePasswordPrimingView.s3", fallback: "Your password is used for security. To change it, you need access to your email and your current password or Recovery Code.")
  }
  internal enum ChangePasswordPrimingViewController {
    /// Presentation/Screen/Settings/ChangePassword/Priming/ChangePasswordPrimingViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordPrimingViewController.s1", fallback: "Change password")
  }
  internal enum ChangePasswordVerifyViewController {
    /// Presentation/Screen/Settings/ChangePassword/VerifyEmail/ChangePasswordVerifyViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ChangePasswordVerifyViewController.s1", fallback: "Confirm Password change")
    /// You will receive a verification email at %@
    internal static func s2(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ChangePasswordVerifyViewController.s2", String(describing: p1), fallback: "You will receive a verification email at %@")
    }
    /// Change password
    internal static let s3 = L10n.tr("Localizable", "ChangePasswordVerifyViewController.s3", fallback: "Change password")
    /// Choose Email
    internal static let s4 = L10n.tr("Localizable", "ChangePasswordVerifyViewController.s4", fallback: "Choose Email")
  }
  internal enum CountryOnboardingViewController {
    /// Select a country
    internal static let selectCountry = L10n.tr("Localizable", "CountryOnboardingViewController.selectCountry", fallback: "Select a country")
    /// START EXPLORING
    internal static let startExploring = L10n.tr("Localizable", "CountryOnboardingViewController.startExploring", fallback: "START EXPLORING")
    /// Providers will depend on where you want to receive your card.
    internal static let subtitle = L10n.tr("Localizable", "CountryOnboardingViewController.subtitle", fallback: "Providers will depend on where you want to receive your card.")
    /// Country Onboarding
    internal static let title = L10n.tr("Localizable", "CountryOnboardingViewController.title", fallback: "Choose your location")
  }
  internal enum CountrySelectorViewController {
    /// Alphabetically ordered
    internal static let alphabeticallyOrdered = L10n.tr("Localizable", "CountrySelectorViewController.alphabeticallyOrdered", fallback: "Alphabetically ordered")
    /// No countries found
    internal static let emptyState = L10n.tr("Localizable", "CountrySelectorViewController.emptyState", fallback: "No countries found")
    /// Country Selector
    internal static let searchPlaceholder = L10n.tr("Localizable", "CountrySelectorViewController.searchPlaceholder", fallback: "Search")
  }
  internal enum CurrencyPickerViewController {
    /// Presentation/Screen/Settings/CurrencyPicker/CurrencyPickerViewController.swift
    internal static let s1 = L10n.tr("Localizable", "CurrencyPickerViewController.s1", fallback: "Currencies")
    /// Search
    internal static let s2 = L10n.tr("Localizable", "CurrencyPickerViewController.s2", fallback: "Search")
    /// MOST USED
    internal static let s3 = L10n.tr("Localizable", "CurrencyPickerViewController.s3", fallback: "MOST USED")
    /// ALPHABETICALLY ORDERED BY COUNTRY
    internal static let s4 = L10n.tr("Localizable", "CurrencyPickerViewController.s4", fallback: "ALPHABETICALLY ORDERED BY COUNTRY")
  }
  internal enum DeliveryMethodPicker {
    /// 2 to 4 business days
    internal static let expressEta = L10n.tr("Localizable", "DeliveryMethodPicker.expressEta", fallback: "2 to 4 business days")
    /// Express shipping
    internal static let expressShipping = L10n.tr("Localizable", "DeliveryMethodPicker.expressShipping", fallback: "Express shipping")
    /// Free
    internal static let free = L10n.tr("Localizable", "DeliveryMethodPicker.free", fallback: "Free")
    /// 5 to 10 business days
    internal static let standardEta = L10n.tr("Localizable", "DeliveryMethodPicker.standardEta", fallback: "5 to 10 business days")
    /// Delivery Method Picker
    internal static let standardShipping = L10n.tr("Localizable", "DeliveryMethodPicker.standardShipping", fallback: "Standard shipping")
  }
  internal enum DetailPresenter {
    /// Presentation/Screen/Detail/DetailPresenter.swift
    internal static func s1(_ p1: Any) -> String {
      return L10n.tr("Localizable", "DetailPresenter.s1", String(describing: p1), fallback: "%@ hours")
    }
    /// (%@ blocks)
    internal static func s2(_ p1: Any) -> String {
      return L10n.tr("Localizable", "DetailPresenter.s2", String(describing: p1), fallback: "(%@ blocks)")
    }
  }
  internal enum DetailViewController {
    /// Fee paid to miners
    internal static let outgoingTxFee = L10n.tr("Localizable", "DetailViewController.outgoingTxFee", fallback: "Fee paid to miners")
    /// Payment hash
    internal static let paymentHash = L10n.tr("Localizable", "DetailViewController.paymentHash", fallback: "Payment hash")
    /// Payment preimage
    internal static let preimage = L10n.tr("Localizable", "DetailViewController.preimage", fallback: "Payment preimage")
    /// How?
    internal static let rbfCta = L10n.tr("Localizable", "DetailViewController.rbfCta", fallback: "How?")
    /// This transaction has RBF (replace-by-fee) enabled. RBF allows the sender to raise the original fee for faster confirmation, but they can also use it to cancel the transaction.
    /// 
    /// Unless you know and trust the sender, consider it a risk until the transaction is confirmed.
    internal static let rbfInfoDesc = L10n.tr("Localizable", "DetailViewController.rbfInfoDesc", fallback: "This transaction has RBF (replace-by-fee) enabled. RBF allows the sender to raise the original fee for faster confirmation, but they can also use it to cancel the transaction.\n\nUnless you know and trust the sender, consider it a risk until the transaction is confirmed.")
    /// How can this transaction be canceled?
    internal static let rbfInfoTitle = L10n.tr("Localizable", "DetailViewController.rbfInfoTitle", fallback: "How can this transaction be canceled?")
    /// Until confirmed, this transaction can be canceled by the sender. How?
    internal static let rbfNotice = L10n.tr("Localizable", "DetailViewController.rbfNotice", fallback: "Until confirmed, this transaction can be canceled by the sender. How?")
    /// Presentation/Screen/Detail/DetailViewController.swift
    internal static let s1 = L10n.tr("Localizable", "DetailViewController.s1", fallback: "This payment failed. You received a refund.")
    /// Received in address
    internal static let s10 = L10n.tr("Localizable", "DetailViewController.s10", fallback: "Received in address")
    /// URL copied.
    internal static let s11 = L10n.tr("Localizable", "DetailViewController.s11", fallback: "URL copied.")
    /// Lightning invoice
    internal static let s13 = L10n.tr("Localizable", "DetailViewController.s13", fallback: "Lightning invoice")
    /// Receiving node
    internal static let s14 = L10n.tr("Localizable", "DetailViewController.s14", fallback: "Receiving node")
    /// Waiting for the recipient to accept the payment.
    internal static let s16 = L10n.tr("Localizable", "DetailViewController.s16", fallback: "Waiting for the recipient to accept the payment.")
    /// This payment is waiting for an on-chain confirmation.
    internal static let s19 = L10n.tr("Localizable", "DetailViewController.s19", fallback: "This payment is waiting for an on-chain confirmation.")
    /// Payment detail
    internal static let s2 = L10n.tr("Localizable", "DetailViewController.s2", fallback: "Payment detail")
    /// Why?
    internal static let s20 = L10n.tr("Localizable", "DetailViewController.s20", fallback: "Why?")
    /// There was no available route for this payment. You will get the refund in approximately %@ %@.
    internal static func s22(_ p1: Any, _ p2: Any) -> String {
      return L10n.tr("Localizable", "DetailViewController.s22", String(describing: p1), String(describing: p2), fallback: "There was no available route for this payment. You will get the refund in approximately %@ %@.")
    }
    /// Transaction ID
    internal static let s3 = L10n.tr("Localizable", "DetailViewController.s3", fallback: "Transaction ID")
    /// Description
    internal static let s4 = L10n.tr("Localizable", "DetailViewController.s4", fallback: "Description")
    /// When
    internal static let s5 = L10n.tr("Localizable", "DetailViewController.s5", fallback: "When")
    /// Amount
    internal static let s6 = L10n.tr("Localizable", "DetailViewController.s6", fallback: "Amount")
    /// Confirmations
    internal static let s7 = L10n.tr("Localizable", "DetailViewController.s7", fallback: "Confirmations")
    /// Network fee
    internal static let s8 = L10n.tr("Localizable", "DetailViewController.s8", fallback: "Network fee")
    /// Sent to address
    internal static let s9 = L10n.tr("Localizable", "DetailViewController.s9", fallback: "Sent to address")
  }
  internal enum DisableFeatureFlagsViewController {
    /// Some of our feature flags can be turned off and on again at your request. These are the ones you can currently modify. Turn the toggles off to disable the selected feature.
    internal static let informationLabel = L10n.tr("Localizable", "DisableFeatureFlagsViewController.informationLabel", fallback: "Some of our feature flags can be turned off and on again at your request. These are the ones you can currently modify. Turn the toggles off to disable the selected feature.")
    /// Security Card
    internal static let nfcLabel = L10n.tr("Localizable", "DisableFeatureFlagsViewController.nfcLabel", fallback: "Security Card")
    /// DisableFeatureFlagsViewController
    internal static let title = L10n.tr("Localizable", "DisableFeatureFlagsViewController.title", fallback: "Your Feature Flags")
  }
  internal enum EmailAlreadyUsedView {
    /// Presentation/Screen/SecurityCenter/SetupEmail/Email/EmailAlreadyUsedView.swift
    internal static let s1 = L10n.tr("Localizable", "EmailAlreadyUsedView.s1", fallback: "Another wallet is already using this email")
    /// support team
    internal static let s2 = L10n.tr("Localizable", "EmailAlreadyUsedView.s2", fallback: "support team")
    /// If you need help with your wallet please reach out to our support team and let us know what happened. We'll be happy to help.
    internal static let s3 = L10n.tr("Localizable", "EmailAlreadyUsedView.s3", fallback: "If you need help with your wallet please reach out to our support team and let us know what happened. We'll be happy to help.")
  }
  internal enum EmailClientsPicker {
    /// Presentation/Screen/SecurityCenter/SetupEmail/VerifyEmail/EmailClientsPicker.swift
    internal static let s1 = L10n.tr("Localizable", "EmailClientsPicker.s1", fallback: "Cancel")
  }
  internal enum EmailPrimingViewController {
    /// Presentation/Screen/SecurityCenter/SetupEmail/Priming/EmailPrimingViewController.swift
    internal static let s1 = L10n.tr("Localizable", "EmailPrimingViewController.s1", fallback: "START")
    /// I DON'T WANT TO USE MY EMAIL
    internal static let s2 = L10n.tr("Localizable", "EmailPrimingViewController.s2", fallback: "I DON'T WANT TO USE MY EMAIL")
    /// Are you sure you don't want email recovery?
    internal static let s3 = L10n.tr("Localizable", "EmailPrimingViewController.s3", fallback: "Are you sure you don't want email recovery?")
    /// You can come back if you change your mind later.
    internal static let s4 = L10n.tr("Localizable", "EmailPrimingViewController.s4", fallback: "You can come back if you change your mind later.")
    /// Cancel
    internal static let s5 = L10n.tr("Localizable", "EmailPrimingViewController.s5", fallback: "Cancel")
    /// I'm sure
    internal static let s6 = L10n.tr("Localizable", "EmailPrimingViewController.s6", fallback: "I'm sure")
  }
  internal enum EmergencyKitSlides {
    /// Emergency Kit
    internal static let s1 = L10n.tr("Localizable", "EmergencyKitSlides.s1", fallback: "Emergency Kit")
    /// Continue
    internal static let s10 = L10n.tr("Localizable", "EmergencyKitSlides.s10", fallback: "Continue")
    /// Abort
    internal static let s11 = L10n.tr("Localizable", "EmergencyKitSlides.s11", fallback: "Abort")
    /// Your Emergency Kit is a PDF document with information and instructions to independently transfer your funds.
    internal static let s12 = L10n.tr("Localizable", "EmergencyKitSlides.s12", fallback: "Your Emergency Kit is a PDF document with information and instructions to independently transfer your funds.")
    /// By combining the Emergency Kit and your Recovery Code, you will have total, undisputed control over your funds.
    internal static let s13 = L10n.tr("Localizable", "EmergencyKitSlides.s13", fallback: "By combining the Emergency Kit and your Recovery Code, you will have total, undisputed control over your funds.")
    /// CREATE YOUR EMERGENCY KIT
    internal static let s2 = L10n.tr("Localizable", "EmergencyKitSlides.s2", fallback: "CREATE YOUR EMERGENCY KIT")
    /// One document
    internal static let s4 = L10n.tr("Localizable", "EmergencyKitSlides.s4", fallback: "One document")
    /// Your private keys are securely encrypted with your Recovery Code, so you can save it online.
    internal static let s5 = L10n.tr("Localizable", "EmergencyKitSlides.s5", fallback: "Your private keys are securely encrypted with your Recovery Code, so you can save it online.")
    /// Stored online
    internal static let s6 = L10n.tr("Localizable", "EmergencyKitSlides.s6", fallback: "Stored online")
    /// Complete Ownership
    internal static let s7 = L10n.tr("Localizable", "EmergencyKitSlides.s7", fallback: "Complete Ownership")
    /// You haven’t finished exporting up your Emergency Kit. You can restart this setup later.
    internal static let s8 = L10n.tr("Localizable", "EmergencyKitSlides.s8", fallback: "You haven’t finished exporting up your Emergency Kit. You can restart this setup later.")
    /// Abort Emergency Kit export?
    internal static let s9 = L10n.tr("Localizable", "EmergencyKitSlides.s9", fallback: "Abort Emergency Kit export?")
  }
  internal enum EnterFeeManuallyTableViewCell {
    /// Presentation/Screen/NewOperation/ChildViews/EditFee/SelectFee/Cell/EnterFeeManuallyTableViewCell.swift
    internal static let s1 = L10n.tr("Localizable", "EnterFeeManuallyTableViewCell.s1", fallback: "MANUALLY SELECTED FEE")
    /// ENTER FEE MANUALLY
    internal static let s2 = L10n.tr("Localizable", "EnterFeeManuallyTableViewCell.s2", fallback: "ENTER FEE MANUALLY")
  }
  internal enum ErrorView {
    /// GO BACK
    internal static let goBack = L10n.tr("Localizable", "ErrorView.goBack", fallback: "GO BACK")
    /// Presentation/Component/NewOpError/ErrorView.swift
    internal static let goToHome = L10n.tr("Localizable", "ErrorView.goToHome", fallback: "GO TO HOME")
    /// GO TO SECURITY CENTER
    internal static let goToSecurityCenter = L10n.tr("Localizable", "ErrorView.goToSecurityCenter", fallback: "GO TO SECURITY CENTER")
    /// RETRY
    internal static let retry = L10n.tr("Localizable", "ErrorView.retry", fallback: "RETRY")
    /// SEND REPORT
    internal static let sendReport = L10n.tr("Localizable", "ErrorView.sendReport", fallback: "SEND REPORT")
  }
  internal enum ExpirationTimeOptionView {
    /// Presentation/Component/Receive/Lightning/ExpirationTimeOptionView.swift
    internal static let label = L10n.tr("Localizable", "ExpirationTimeOptionView.label", fallback: "Expiration time")
  }
  internal enum FeeEditorPresenter {
    /// Presentation/Screen/NewOperation/ChildViews/EditFee/FeeEditorPresenter.swift
    internal static let s1 = L10n.tr("Localizable", "FeeEditorPresenter.s1", fallback: "15 days")
  }
  internal enum FinishEmailSetupViewController {
    /// Presentation/Screen/SecurityCenter/SetupEmail/FinishEmailSetup/FinishEmailSetupViewController.swift
    internal static let s1 = L10n.tr("Localizable", "FinishEmailSetupViewController.s1", fallback: "Two things you must understand")
    /// FINISH
    internal static let s2 = L10n.tr("Localizable", "FinishEmailSetupViewController.s2", fallback: "FINISH")
    /// Why can't the password be reset?
    internal static let s3 = L10n.tr("Localizable", "FinishEmailSetupViewController.s3", fallback: "Why can't the password be reset?")
    /// You haven’t finished setting up your recovery method. You can restart this setup later.
    internal static let s4 = L10n.tr("Localizable", "FinishEmailSetupViewController.s4", fallback: "You haven’t finished setting up your recovery method. You can restart this setup later.")
    /// Abort recovery setup?
    internal static let s5 = L10n.tr("Localizable", "FinishEmailSetupViewController.s5", fallback: "Abort recovery setup?")
    /// Cancel
    internal static let s6 = L10n.tr("Localizable", "FinishEmailSetupViewController.s6", fallback: "Cancel")
    /// Abort
    internal static let s7 = L10n.tr("Localizable", "FinishEmailSetupViewController.s7", fallback: "Abort")
  }
  internal enum FinishRecoveryCodeSetupViewController {
    /// Presentation/Screen/SecurityCenter/SetupRecoveryCode/Confirm/FinishRecoveryCodeSetupViewController.swift
    internal static let s1 = L10n.tr("Localizable", "FinishRecoveryCodeSetupViewController.s1", fallback: "Two things you must understand")
    /// FINISH
    internal static let s2 = L10n.tr("Localizable", "FinishRecoveryCodeSetupViewController.s2", fallback: "FINISH")
    /// Failed to create the backup
    internal static let s3 = L10n.tr("Localizable", "FinishRecoveryCodeSetupViewController.s3", fallback: "Failed to create the backup")
    /// Your Recovery Code is used to create an encrypted backup of your private key. To save the backup, you need internet connection.
    /// 
    /// Please check your connection and try again.
    internal static let s4 = L10n.tr("Localizable", "FinishRecoveryCodeSetupViewController.s4", fallback: "Your Recovery Code is used to create an encrypted backup of your private key. To save the backup, you need internet connection.\n\nPlease check your connection and try again.")
    /// Retry
    internal static let s5 = L10n.tr("Localizable", "FinishRecoveryCodeSetupViewController.s5", fallback: "Retry")
    /// Cancel
    internal static let s6 = L10n.tr("Localizable", "FinishRecoveryCodeSetupViewController.s6", fallback: "Cancel")
  }
  internal enum GenerateRecoveryCodeViewController {
    /// Presentation/Screen/SecurityCenter/SetupRecoveryCode/Generate/GenerateRecoveryCodeViewController.swift
    internal static let s1 = L10n.tr("Localizable", "GenerateRecoveryCodeViewController.s1", fallback: "Write down your Recovery Code")
    /// Use pen and paper. For security, don't save this on your phone or in the cloud.
    internal static let s2 = L10n.tr("Localizable", "GenerateRecoveryCodeViewController.s2", fallback: "Use pen and paper. For security, don't save this on your phone or in the cloud.")
    /// CONTINUE
    internal static let s3 = L10n.tr("Localizable", "GenerateRecoveryCodeViewController.s3", fallback: "CONTINUE")
    /// Abort Recovery Code setup?
    internal static let s4 = L10n.tr("Localizable", "GenerateRecoveryCodeViewController.s4", fallback: "Abort Recovery Code setup?")
    /// Cancel
    internal static let s5 = L10n.tr("Localizable", "GenerateRecoveryCodeViewController.s5", fallback: "Cancel")
    /// Abort
    internal static let s6 = L10n.tr("Localizable", "GenerateRecoveryCodeViewController.s6", fallback: "Abort")
    /// Your Recovery Code won't work unless you finish.
    internal static let s7 = L10n.tr("Localizable", "GenerateRecoveryCodeViewController.s7", fallback: "Your Recovery Code won't work unless you finish.")
  }
  internal enum GetStartedViewController {
    /// Presentation/Screen/GetStarted/GetStartedViewController.swift
    internal static let s1 = L10n.tr("Localizable", "GetStartedViewController.s1", fallback: "Self-custodial wallet\nfor bitcoin and lightning.")
    /// CREATE A NEW WALLET
    internal static let s5 = L10n.tr("Localizable", "GetStartedViewController.s5", fallback: "CREATE A NEW WALLET")
    /// RECOVER EXISTING WALLET
    internal static let s6 = L10n.tr("Localizable", "GetStartedViewController.s6", fallback: "RECOVER EXISTING WALLET")
  }
  internal enum HelpEmergencyKitView {
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Help/HelpEmergencyKitView.swift
    internal static let s1 = L10n.tr("Localizable", "HelpEmergencyKitView.s1", fallback: "Can’t find the verification code?")
    /// 6-digit number
    internal static let s2 = L10n.tr("Localizable", "HelpEmergencyKitView.s2", fallback: "6-digit number")
    /// The verification code is a 6-digit number, located at the top-right corner of your Emergency Kit.
    internal static let s5 = L10n.tr("Localizable", "HelpEmergencyKitView.s5", fallback: "The verification code is a 6-digit number, located at the top-right corner of your Emergency Kit.")
  }
  internal enum Home {
    /// Level-up your payments. Save with each payment by activating Taproot.
    internal static let activateTaproot = L10n.tr("Localizable", "Home.activateTaproot", fallback: "Level-up your payments. Save with each payment by activating Taproot.")
    /// Level-up your payments.
    internal static let activateTaprootHighlight = L10n.tr("Localizable", "Home.activateTaprootHighlight", fallback: "Level-up your payments.")
    /// Back up your wallet. Create a backup to never lose access to your wallet.
    internal static let backUp = L10n.tr("Localizable", "Home.backUp", fallback: "Back up your wallet. Create a backup to never lose access to your wallet.")
    /// Presentation/Screen/Home/Home+ActionCard.swift
    internal static let boldBackUp = L10n.tr("Localizable", "Home.boldBackUp", fallback: "Back up your wallet")
    /// The Bitcoin Network is congested. Fees are high, and confirmation times are slow.
    internal static let highFeesBannerTitle = L10n.tr("Localizable", "Home.highFeesBannerTitle", fallback: "The Bitcoin Network is congested. Fees are high, and confirmation times are slow.")
    /// Upgrade to iOS 15 or greater to keep getting the latest features and security updates.
    internal static let iosUnder15Banner = L10n.tr("Localizable", "Home.iOSUnder15Banner", fallback: "Upgrade to iOS 15 or greater to keep getting the latest features and security updates.")
    /// RECEIVE
    internal static let receiveCTA = L10n.tr("Localizable", "Home.receiveCTA", fallback: "RECEIVE")
    /// SEND
    internal static let sendCTA = L10n.tr("Localizable", "Home.sendCTA", fallback: "SEND")
    /// Welcome to your new homescreen!
    /// Tap or swipe up to see your transactions.
    internal static let transactionListTooltip = L10n.tr("Localizable", "Home.transactionListTooltip", fallback: "Welcome to your new homescreen!\nTap or swipe up to see your transactions.")
  }
  internal enum HomeViewController {
    /// Presentation/Screen/Home/HomeViewController.swift
    internal static let s1 = L10n.tr("Localizable", "HomeViewController.s1", fallback: "Report a problem")
    /// Send feedback
    internal static let s2 = L10n.tr("Localizable", "HomeViewController.s2", fallback: "Send feedback")
    /// Cancel
    internal static let s3 = L10n.tr("Localizable", "HomeViewController.s3", fallback: "Cancel")
  }
  internal enum KeyboardToolbar {
    /// Next
    internal static let next = L10n.tr("Localizable", "KeyboardToolbar.next", fallback: "Next")
    /// Previous
    internal static let previous = L10n.tr("Localizable", "KeyboardToolbar.previous", fallback: "Previous")
  }
  internal enum LNURLFirstTimeViewController {
    /// Use LNURL to receive payments without having to share invoices. You can only use it with other services that support it.
    internal static let description = L10n.tr("Localizable", "LNURLFirstTimeViewController.description", fallback: "Use LNURL to receive payments without having to share invoices. You can only use it with other services that support it.")
    /// Presentation/Screen/LNURL/FirstTime/LNURLFirstTimeViewController.swift
    internal static let title = L10n.tr("Localizable", "LNURLFirstTimeViewController.title", fallback: "Scan and receive\nlightning payments")
  }
  internal enum LNURLFromSendViewController {
    /// This seems like a LNURL code. It allows you to receive bitcoin via lightning, instead of sending it. Do you want to use it?
    internal static let description = L10n.tr("Localizable", "LNURLFromSendViewController.description", fallback: "This seems like a LNURL code. It allows you to receive bitcoin via lightning, instead of sending it. Do you want to use it?")
    /// GO BACK TO SEND
    internal static let goBack = L10n.tr("Localizable", "LNURLFromSendViewController.goBack", fallback: "GO BACK TO SEND")
    /// RECEIVE BITCOIN
    internal static let receiveBitcoin = L10n.tr("Localizable", "LNURLFromSendViewController.receiveBitcoin", fallback: "RECEIVE BITCOIN")
    /// Presentation/Screen/LNURL/FromSend/LNURLFromSendViewController.swift
    internal static let title = L10n.tr("Localizable", "LNURLFromSendViewController.title", fallback: "Looking to receive via lightning?")
  }
  internal enum LNURLManuallyEnterQRViewController {
    /// CONFIRM LINK
    internal static let confirm = L10n.tr("Localizable", "LNURLManuallyEnterQRViewController.confirm", fallback: "CONFIRM LINK")
    /// Your clipboard is empty
    internal static let emptyClipboard = L10n.tr("Localizable", "LNURLManuallyEnterQRViewController.emptyClipboard", fallback: "Your clipboard is empty")
    /// LNURL link
    internal static let inputLabel = L10n.tr("Localizable", "LNURLManuallyEnterQRViewController.inputLabel", fallback: "LNURL link")
    /// Not an LNURLw link
    internal static let invalid = L10n.tr("Localizable", "LNURLManuallyEnterQRViewController.invalid", fallback: "Not an LNURLw link")
    /// PASTE FROM CLIPBOARD
    internal static let pasteFromClipboard = L10n.tr("Localizable", "LNURLManuallyEnterQRViewController.pasteFromClipboard", fallback: "PASTE FROM CLIPBOARD")
    /// Presentation/Screen/LNURL/ScanQR/ManuallyEnter/LNURLScanQRViewController.swift
    internal static let title = L10n.tr("Localizable", "LNURLManuallyEnterQRViewController.title", fallback: "Receive")
    /// An error occurred. Copy and paste it again
    internal static let unexpectedError = L10n.tr("Localizable", "LNURLManuallyEnterQRViewController.unexpectedError", fallback: "An error occurred. Copy and paste it again")
  }
  internal enum LNURLScanQRViewController {
    /// ENTER LNURL LINK
    internal static let enterManually = L10n.tr("Localizable", "LNURLScanQRViewController.enterManually", fallback: "ENTER LNURL LINK")
    /// Scan an LNURL QR to
    /// receive bitcoin
    internal static let helper = L10n.tr("Localizable", "LNURLScanQRViewController.helper", fallback: "Scan an LNURL QR to\nreceive bitcoin")
    /// Presentation/Screen/LNURL/ScanQR/LNURLScanQRViewController.swift
    internal static let title = L10n.tr("Localizable", "LNURLScanQRViewController.title", fallback: "Receive")
    /// USE LNURL LINK IN CLIPBOARD
    internal static let useClipboard = L10n.tr("Localizable", "LNURLScanQRViewController.useClipboard", fallback: "USE LNURL LINK IN CLIPBOARD")
  }
  internal enum LNURLWithdrawPresenter {
    /// This code was used by another wallet, and can't be used again.
    internal static let alreadyUsedDescription = L10n.tr("Localizable", "LNURLWithdrawPresenter.alreadyUsedDescription", fallback: "This code was used by another wallet, and can't be used again.")
    /// Code already used
    internal static let alreadyUsedTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.alreadyUsedTitle", fallback: "Code already used")
    /// The service that created this code is not available in your country.
    internal static let countryNotSupportedDescription = L10n.tr("Localizable", "LNURLWithdrawPresenter.countryNotSupportedDescription", fallback: "The service that created this code is not available in your country.")
    /// Country not supported
    internal static let countryNotSupportedTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.countryNotSupportedTitle", fallback: "Country not supported")
    /// Your lightning invoice expired, and %@ didn't complete the payment. Please, contact them for more information.
    internal static func expiredInvoiceDescription(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawPresenter.expiredInvoiceDescription", String(describing: p1), fallback: "Your lightning invoice expired, and %@ didn't complete the payment. Please, contact them for more information.")
    }
    /// Your payment failed
    internal static let expiredInvoiceTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.expiredInvoiceTitle", fallback: "Your payment failed")
    /// Your lightning invoice expired, and %@ didn't complete the payment.
    internal static func failedNotificationBody(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawPresenter.failedNotificationBody", String(describing: p1), fallback: "Your lightning invoice expired, and %@ didn't complete the payment.")
    }
    /// Your payment failed
    internal static let failedNotificationTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.failedNotificationTitle", fallback: "Your payment failed")
    /// It doesn't seem to be one. Please, double-check its source. Keep in mind you can only use LNURL with services that support it.
    internal static let invalidCodeDescription = L10n.tr("Localizable", "LNURLWithdrawPresenter.invalidCodeDescription", fallback: "It doesn't seem to be one. Please, double-check its source. Keep in mind you can only use LNURL with services that support it.")
    /// Presentation/Screen/LNURL/Withdraw/LNURLWithdrawPresenter.swift
    internal static let invalidCodeTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.invalidCodeTitle", fallback: "Is it a LNURL code?")
    /// Invoice
    internal static let invoice = L10n.tr("Localizable", "LNURLWithdrawPresenter.invoice", fallback: "Invoice")
    /// It seems you don't have any funds to withdraw from %@. Please, check that your balance isn't empty.
    internal static func noAvailableBalanceDescription(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawPresenter.noAvailableBalanceDescription", String(describing: p1), fallback: "It seems you don't have any funds to withdraw from %@. Please, check that your balance isn't empty.")
    }
    /// There are no funds to withdraw
    internal static let noAvailableBalanceTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.noAvailableBalanceTitle", fallback: "There are no funds to withdraw")
    /// It seems %@ couldn't find a route to send you the payment. We suggest you contact %@ to let them know.
    internal static func noRouteDescription(_ p1: Any, _ p2: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawPresenter.noRouteDescription", String(describing: p1), String(describing: p2), fallback: "It seems %@ couldn't find a route to send you the payment. We suggest you contact %@ to let them know.")
    }
    /// There's no available route
    internal static let noRouteTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.noRouteTitle", fallback: "There's no available route")
    /// You'll receive your payment as soon as %@ completes it.
    internal static func pendingNotificationBody(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawPresenter.pendingNotificationBody", String(describing: p1), fallback: "You'll receive your payment as soon as %@ completes it.")
    }
    /// Your payment is on the way
    internal static let pendingNotificationTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.pendingNotificationTitle", fallback: "Your payment is on the way")
    /// Received message
    internal static let receivedMessage = L10n.tr("Localizable", "LNURLWithdrawPresenter.receivedMessage", fallback: "Received message")
    /// The LNURL expired before the payment was made. Please, request a new one.
    internal static let requestExpiredDescription = L10n.tr("Localizable", "LNURLWithdrawPresenter.requestExpiredDescription", fallback: "The LNURL expired before the payment was made. Please, request a new one.")
    /// This withdrawal request has expired
    internal static let requestExpiredTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.requestExpiredTitle", fallback: "This withdrawal request has expired")
    /// Something failed and we aren't sure what it was. Please send us a report to help us find out what happened.
    internal static let unknownErrorDescription = L10n.tr("Localizable", "LNURLWithdrawPresenter.unknownErrorDescription", fallback: "Something failed and we aren't sure what it was. Please send us a report to help us find out what happened.")
    /// Something went wrong
    internal static let unknownErrorTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.unknownErrorTitle", fallback: "Something went wrong")
    /// The service that created the LNURL code is unavailable. Please, try again later.
    internal static let unresponsiveDescription = L10n.tr("Localizable", "LNURLWithdrawPresenter.unresponsiveDescription", fallback: "The service that created the LNURL code is unavailable. Please, try again later.")
    /// %@ is not responding
    internal static func unresponsiveTitle(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawPresenter.unresponsiveTitle", String(describing: p1), fallback: "%@ is not responding")
    }
    /// This is a valid LNURL, but not for this operation. Please, double-check its source. Keep in mind you can only use LNURL to withdraw funds.
    internal static let wrongTagDescription = L10n.tr("Localizable", "LNURLWithdrawPresenter.wrongTagDescription", fallback: "This is a valid LNURL, but not for this operation. Please, double-check its source. Keep in mind you can only use LNURL to withdraw funds.")
    /// Is it a LNURL withdraw?
    internal static let wrongTagTitle = L10n.tr("Localizable", "LNURLWithdrawPresenter.wrongTagTitle", fallback: "Is it a LNURL withdraw?")
  }
  internal enum LNURLWithdrawViewController {
    /// Contacting %@...
    internal static func contacting(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawViewController.contacting", String(describing: p1), fallback: "Contacting %@...")
    }
    /// Copy to clipboard
    internal static let copyToClipboard = L10n.tr("Localizable", "LNURLWithdrawViewController.copyToClipboard", fallback: "Copy to clipboard")
    /// Loading...
    internal static let loading = L10n.tr("Localizable", "LNURLWithdrawViewController.loading", fallback: "Loading...")
    /// Receiving from %@...
    internal static func receiving(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawViewController.receiving", String(describing: p1), fallback: "Receiving from %@...")
    }
    /// Presentation/Screen/LNURL/Withdraw/LNURLWithdrawViewController.swift
    internal static let title = L10n.tr("Localizable", "LNURLWithdrawViewController.title", fallback: "Receive")
    /// %@ is taking too long to pay
    internal static func tooLong(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawViewController.tooLong", String(describing: p1), fallback: "%@ is taking too long to pay")
    }
    /// You can choose to wait here or leave, and receive a notification when the payment completes. If the payment doesn't complete, please contact %@
    internal static func tooLongDescription(_ p1: Any) -> String {
      return L10n.tr("Localizable", "LNURLWithdrawViewController.tooLongDescription", String(describing: p1), fallback: "You can choose to wait here or leave, and receive a notification when the payment completes. If the payment doesn't complete, please contact %@")
    }
  }
  internal enum LightningAdvancedOptionsView {
    /// Presentation/Component/Receive/Lightning/LightningAdvancedOptionsView.swift
    internal static let header = L10n.tr("Localizable", "LightningAdvancedOptionsView.header", fallback: "Invoice settings")
    /// Hide settings
    internal static let hide = L10n.tr("Localizable", "LightningAdvancedOptionsView.hide", fallback: "Hide settings")
  }
  internal enum LightningNetworkSettings {
    /// https://blog.muun.com/turbo-channels/
    internal static let blogPost = L10n.tr("Localizable", "LightningNetworkSettings.blogPost", fallback: "https://blog.muun.com/turbo-channels/")
    /// Receiving some lightning payments will take much longer.
    internal static let confirmDescription = L10n.tr("Localizable", "LightningNetworkSettings.confirmDescription", fallback: "Receiving some lightning payments will take much longer.")
    /// Disable turbo channels?
    internal static let confirmTitle = L10n.tr("Localizable", "LightningNetworkSettings.confirmTitle", fallback: "Disable turbo channels?")
    /// Disable
    internal static let disable = L10n.tr("Localizable", "LightningNetworkSettings.disable", fallback: "Disable")
    /// Learn more about the trade-offs of turbo channels.
    internal static let learnMore = L10n.tr("Localizable", "LightningNetworkSettings.learnMore", fallback: "Learn more about the trade-offs of turbo channels.")
    /// Learn more
    internal static let learnMoreUnderline = L10n.tr("Localizable", "LightningNetworkSettings.learnMoreUnderline", fallback: "Learn more")
    /// In Muun, you can receive funds via the Bitcoin Network or the Lightning Network.
    /// 
    /// Many services don't support Lightning yet, so when you tap on the Receive button, your wallet defaults to the Bitcoin Network and shows a bitcoin address. By defaulting to Lightning, your wallet will show a lightning invoice, and you'll need to manually switch to Bitcoin each time you need a bitcoin address.
    internal static let lightningDefaultDescription = L10n.tr("Localizable", "LightningNetworkSettings.lightningDefaultDescription", fallback: "In Muun, you can receive funds via the Bitcoin Network or the Lightning Network.\n\nMany services don't support Lightning yet, so when you tap on the Receive button, your wallet defaults to the Bitcoin Network and shows a bitcoin address. By defaulting to Lightning, your wallet will show a lightning invoice, and you'll need to manually switch to Bitcoin each time you need a bitcoin address.")
    /// Default to Lightning on Receive
    internal static let lightningDefaultTitle = L10n.tr("Localizable", "LightningNetworkSettings.lightningDefaultTitle", fallback: "Default to Lightning on Receive")
    /// LightningNetworkSettings
    internal static let title = L10n.tr("Localizable", "LightningNetworkSettings.title", fallback: "Lightning Network")
    /// Turbo channels
    internal static let turboChannels = L10n.tr("Localizable", "LightningNetworkSettings.turboChannels", fallback: "Turbo channels")
  }
  internal enum LogOutViewController {
    /// Presentation/Screen/Settings/LogOut/LogOutViewController.swift
    internal static let s1 = L10n.tr("Localizable", "LogOutViewController.s1", fallback: "You were logged out")
    /// RESTART
    internal static let s2 = L10n.tr("Localizable", "LogOutViewController.s2", fallback: "RESTART")
    /// You entered a wrong pin 3 times in a row. As a security measure, you were logged out. Please restart Muun to recover your wallet.
    internal static let s3 = L10n.tr("Localizable", "LogOutViewController.s3", fallback: "You entered a wrong pin 3 times in a row. As a security measure, you were logged out. Please restart Muun to recover your wallet.")
  }
  internal enum MUDetailRowView {
    /// Presentation/Screen/Detail/MUDetailRowView.swift
    internal static let s1 = L10n.tr("Localizable", "MUDetailRowView.s1", fallback: "Copied to clipboard")
  }
  internal enum ManualSaveEmergencyKitView {
    /// Make it accesible. You should be able to access your Kit at all times, even if your phone is lost, stolen or stops working.
    internal static let accesible = L10n.tr("Localizable", "ManualSaveEmergencyKitView.accesible", fallback: "Make it accesible. You should be able to access your Kit at all times, even if your phone is lost, stolen or stops working.")
    /// Make it accesible.
    internal static let accesibleBold = L10n.tr("Localizable", "ManualSaveEmergencyKitView.accesibleBold", fallback: "Make it accesible.")
    /// SAVE MANUALLY
    internal static let save = L10n.tr("Localizable", "ManualSaveEmergencyKitView.save", fallback: "SAVE MANUALLY")
    /// Don’t prioritize secrecy. Remember, your Kit is encrypted. Without your Recovery Code, the Kit is harmless. 
    internal static let secrecy = L10n.tr("Localizable", "ManualSaveEmergencyKitView.secrecy", fallback: "Don’t prioritize secrecy. Remember, your Kit is encrypted. Without your Recovery Code, the Kit is harmless. ")
    /// Don’t prioritize secrecy.
    internal static let secrecyBold = L10n.tr("Localizable", "ManualSaveEmergencyKitView.secrecyBold", fallback: "Don’t prioritize secrecy.")
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Share/ManualSaveEmergencyKitView.swift
    internal static let title = L10n.tr("Localizable", "ManualSaveEmergencyKitView.title", fallback: "Saving the Kit manually? Here’s some advice.")
    /// Make it easy to update. You should always have the latest Kit at hand, an old Kit won’t work.
    internal static let update = L10n.tr("Localizable", "ManualSaveEmergencyKitView.update", fallback: "Make it easy to update. You should always have the latest Kit at hand, an old Kit won’t work.")
    /// Make it easy to update.
    internal static let updateBold = L10n.tr("Localizable", "ManualSaveEmergencyKitView.updateBold", fallback: "Make it easy to update.")
  }
  internal enum ManuallyEnterFeeViewController {
    /// Presentation/Screen/NewOperation/ChildViews/EditFee/ManuallyEnterFee/ManuallyEnterFeeViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ManuallyEnterFeeViewController.s1", fallback: "Edit network fee")
    /// Not enough funds.
    internal static let s11 = L10n.tr("Localizable", "ManuallyEnterFeeViewController.s11", fallback: "Not enough funds.")
    /// Fee is very low. This transaction may take days to confirm.
    internal static let s12 = L10n.tr("Localizable", "ManuallyEnterFeeViewController.s12", fallback: "Fee is very low. This transaction may take days to confirm.")
    /// Fee is too low. The bitcoin network is experiencing unusually high traffic and rejecting transactions with fee rates below %@ sat/vbyte.
    internal static func s13(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ManuallyEnterFeeViewController.s13", String(describing: p1), fallback: "Fee is too low. The bitcoin network is experiencing unusually high traffic and rejecting transactions with fee rates below %@ sat/vbyte.")
    }
    /// Enter a fee manually. What's this?
    internal static let s2 = L10n.tr("Localizable", "ManuallyEnterFeeViewController.s2", fallback: "Enter a fee manually. What's this?")
    /// What's this?
    internal static let s3 = L10n.tr("Localizable", "ManuallyEnterFeeViewController.s3", fallback: "What's this?")
    /// sat/vbyte
    internal static let s4 = L10n.tr("Localizable", "ManuallyEnterFeeViewController.s4", fallback: "sat/vbyte")
    /// CONFIRM FEE
    internal static let s5 = L10n.tr("Localizable", "ManuallyEnterFeeViewController.s5", fallback: "CONFIRM FEE")
    /// Less than %@
    internal static func s7(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ManuallyEnterFeeViewController.s7", String(describing: p1), fallback: "Less than %@")
    }
    /// Fee is too low. Enter a fee of at least %@ sat/vbyte
    internal static func s8(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ManuallyEnterFeeViewController.s8", String(describing: p1), fallback: "Fee is too low. Enter a fee of at least %@ sat/vbyte")
    }
    /// Fee is too high. Enter a fee lower than %@ sat/vbyte
    internal static func s9(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ManuallyEnterFeeViewController.s9", String(describing: p1), fallback: "Fee is too high. Enter a fee lower than %@ sat/vbyte")
    }
  }
  internal enum ManuallyEnterQRViewController {
    /// Presentation/Screen/NewOperation/ScanQR/EnterManually/ManuallyEnterQRViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ManuallyEnterQRViewController.s1", fallback: "Text address or invoice")
    /// CONTINUE
    internal static let s2 = L10n.tr("Localizable", "ManuallyEnterQRViewController.s2", fallback: "CONTINUE")
    /// PASTE FROM CLIPBOARD
    internal static let s3 = L10n.tr("Localizable", "ManuallyEnterQRViewController.s3", fallback: "PASTE FROM CLIPBOARD")
    /// Send bitcoin
    internal static let s4 = L10n.tr("Localizable", "ManuallyEnterQRViewController.s4", fallback: "Send bitcoin")
    /// Not an address or invoice
    internal static let s5 = L10n.tr("Localizable", "ManuallyEnterQRViewController.s5", fallback: "Not an address or invoice")
    /// You'll send funds to your Muun wallet
    internal static let s6 = L10n.tr("Localizable", "ManuallyEnterQRViewController.s6", fallback: "You'll send funds to your Muun wallet")
    /// Your clipboard is empty
    internal static let s7 = L10n.tr("Localizable", "ManuallyEnterQRViewController.s7", fallback: "Your clipboard is empty")
    /// An error occurred. Copy and paste it again
    internal static let s8 = L10n.tr("Localizable", "ManuallyEnterQRViewController.s8", fallback: "An error occurred. Copy and paste it again")
  }
  internal enum MarketplaceViewController {
    /// Add your voice
    internal static let emptyAddYourVoice = L10n.tr("Localizable", "MarketplaceViewController.emptyAddYourVoice", fallback: "Add your voice")
    /// Choose a different country
    internal static let emptyChooseCountry = L10n.tr("Localizable", "MarketplaceViewController.emptyChooseCountry", fallback: "Choose a different country")
    /// %@ to help us prioritize which country we should add next.
    internal static func emptyContactUs(_ p1: Any) -> String {
      return L10n.tr("Localizable", "MarketplaceViewController.emptyContactUs", String(describing: p1), fallback: "%@ to help us prioritize which country we should add next.")
    }
    /// Unfortunately, no provider currently ships to %@.
    internal static func emptyMessage(_ p1: Any) -> String {
      return L10n.tr("Localizable", "MarketplaceViewController.emptyMessage", String(describing: p1), fallback: "Unfortunately, no provider currently ships to %@.")
    }
    /// Marketplace
    internal static let title = L10n.tr("Localizable", "MarketplaceViewController.title", fallback: "Marketplace")
  }
  internal enum NewOp {
    /// Presentation/Screen/NewOperation/NewOp+MoreInfo.swift
    internal static let s1 = L10n.tr("Localizable", "NewOp.s1", fallback: "Full Address")
    /// Why will this payment take longer?
    internal static let s10 = L10n.tr("Localizable", "NewOp.s10", fallback: "Why will this payment take longer?")
    /// This lightning payment requires a confirmed on-chain transaction. It takes an average of 10 minutes to confirm
    internal static let s11 = L10n.tr("Localizable", "NewOp.s11", fallback: "This lightning payment requires a confirmed on-chain transaction. It takes an average of 10 minutes to confirm")
    /// Receiving node details
    internal static let s2 = L10n.tr("Localizable", "NewOp.s2", fallback: "Receiving node details")
    /// OPEN IN NODE EXPLORER
    internal static let s3 = L10n.tr("Localizable", "NewOp.s3", fallback: "OPEN IN NODE EXPLORER")
    /// Confirmation needed
    internal static let s4 = L10n.tr("Localizable", "NewOp.s4", fallback: "Confirmation needed")
    /// Network fee and confirmation times
    internal static let s5 = L10n.tr("Localizable", "NewOp.s5", fallback: "Network fee and confirmation times")
    /// Manual fee and confirmation times
    internal static let s6 = L10n.tr("Localizable", "NewOp.s6", fallback: "Manual fee and confirmation times")
    /// This lightning payment involves an on-chain transaction.
    /// To complete the payment, the transaction must be confirmed.
    internal static let s7 = L10n.tr("Localizable", "NewOp.s7", fallback: "This lightning payment involves an on-chain transaction.\nTo complete the payment, the transaction must be confirmed.")
    /// Muun calculates and suggests the optimal fee needed to confirm your transaction in less than 30 minutes.
    /// 
    /// A higher fee gives more priority to your transaction, while a transaction with a lower fee may take hours to confirm.
    /// 
    /// Optimal fees rise when there is more activity on the network. If fees increase while your transaction is still unconfirmed, it may take longer to get confirmed.
    internal static let s8 = L10n.tr("Localizable", "NewOp.s8", fallback: "Muun calculates and suggests the optimal fee needed to confirm your transaction in less than 30 minutes.\n\nA higher fee gives more priority to your transaction, while a transaction with a lower fee may take hours to confirm.\n\nOptimal fees rise when there is more activity on the network. If fees increase while your transaction is still unconfirmed, it may take longer to get confirmed.")
    /// Satoshis per virtual byte (sat/vbyte) is the unit to measure the priority of a transaction.
    /// 
    /// A higher fee gives more priority to your transaction, while a payment with a lower fee may take hours to confirm.
    /// 
    /// Fees rise when there is more activity on the network. If fees increase while your payment is still unconfirmed, it may take longer to get confirmed.
    internal static let s9 = L10n.tr("Localizable", "NewOp.s9", fallback: "Satoshis per virtual byte (sat/vbyte) is the unit to measure the priority of a transaction.\n\nA higher fee gives more priority to your transaction, while a payment with a lower fee may take hours to confirm.\n\nFees rise when there is more activity on the network. If fees increase while your payment is still unconfirmed, it may take longer to get confirmed.")
  }
  internal enum NewOpAmountFilledDataView {
    /// Presentation/Screen/NewOperation/ChildViews/FilledData/NewOpAmountFilledDataView.swift
    internal static let s1 = L10n.tr("Localizable", "NewOpAmountFilledDataView.s1", fallback: "Amount")
    /// Network fee
    internal static let s2 = L10n.tr("Localizable", "NewOpAmountFilledDataView.s2", fallback: "Network fee")
    /// Total
    internal static let s3 = L10n.tr("Localizable", "NewOpAmountFilledDataView.s3", fallback: "Total")
  }
  internal enum NewOpAmountView {
    /// Presentation/Screen/NewOperation/ChildViews/Amount/NewOpAmountView.swift
    internal static let s1 = L10n.tr("Localizable", "NewOpAmountView.s1", fallback: "CONFIRM AMOUNT")
    /// Balance: %@ %@
    internal static func s2(_ p1: Any, _ p2: Any) -> String {
      return L10n.tr("Localizable", "NewOpAmountView.s2", String(describing: p1), String(describing: p2), fallback: "Balance: %@ %@")
    }
    /// Use all funds
    internal static let s3 = L10n.tr("Localizable", "NewOpAmountView.s3", fallback: "Use all funds")
    /// NOT ENOUGH FUNDS
    internal static let s4 = L10n.tr("Localizable", "NewOpAmountView.s4", fallback: "NOT ENOUGH FUNDS")
    /// AMOUNT IS TOO SMALL
    internal static let s5 = L10n.tr("Localizable", "NewOpAmountView.s5", fallback: "AMOUNT IS TOO SMALL")
  }
  internal enum NewOpConfirmView {
    /// Presentation/Screen/NewOperation/ChildViews/Confirm/NewOpConfirmView.swift
    internal static let s1 = L10n.tr("Localizable", "NewOpConfirmView.s1", fallback: "SEND")
  }
  internal enum NewOpDescriptionFilledDataView {
    /// Presentation/Screen/NewOperation/ChildViews/FilledData/NewOpDescriptionFilledDataView.swift
    internal static let s1 = L10n.tr("Localizable", "NewOpDescriptionFilledDataView.s1", fallback: "Note")
  }
  internal enum NewOpDescriptionView {
    /// Presentation/Screen/NewOperation/ChildViews/Description/NewOpDescriptionView.swift
    internal static let s1 = L10n.tr("Localizable", "NewOpDescriptionView.s1", fallback: "CONFIRM NOTE")
    /// Write a note
    internal static let s2 = L10n.tr("Localizable", "NewOpDescriptionView.s2", fallback: "Write a note")
  }
  internal enum NewOpDestinationFilledDataView {
    /// Presentation/Screen/NewOperation/ChildViews/FilledData/NewOpDestinationFilledDataView.swift
    internal static let s1 = L10n.tr("Localizable", "NewOpDestinationFilledDataView.s1", fallback: "To")
  }
  internal enum NewOpError {
    /// This payment is too small
    internal static let s10 = L10n.tr("Localizable", "NewOpError.s10", fallback: "This payment is too small")
    /// This invoice doesn't include an amount
    internal static let s11 = L10n.tr("Localizable", "NewOpError.s11", fallback: "This invoice doesn't include an amount")
    /// An unexpected error occurred
    internal static let s12 = L10n.tr("Localizable", "NewOpError.s12", fallback: "An unexpected error occurred")
    /// This invoice can't be paid
    internal static let s13 = L10n.tr("Localizable", "NewOpError.s13", fallback: "This invoice can't be paid")
    /// Payment failed
    internal static let s14 = L10n.tr("Localizable", "NewOpError.s14", fallback: "Payment failed")
    /// This invoice expired before the payment was made. Please, create or request a new one.
    internal static let s15 = L10n.tr("Localizable", "NewOpError.s15", fallback: "This invoice expired before the payment was made. Please, create or request a new one.")
    /// Please try with another invoice
    internal static let s16 = L10n.tr("Localizable", "NewOpError.s16", fallback: "Please try with another invoice")
    /// support team
    internal static let s17 = L10n.tr("Localizable", "NewOpError.s17", fallback: "support team")
    /// You don’t have enough funds to cover this payment and the network fee.
    internal static let s18 = L10n.tr("Localizable", "NewOpError.s18", fallback: "You don’t have enough funds to cover this payment and the network fee.")
    /// At the moment, you can only pay to invoices that include an amount. Please, create or request a new one.
    internal static let s19 = L10n.tr("Localizable", "NewOpError.s19", fallback: "At the moment, you can only pay to invoices that include an amount. Please, create or request a new one.")
    /// Presentation/Screen/NewOperation/NewOpError.swift
    internal static let s2 = L10n.tr("Localizable", "NewOpError.s2", fallback: "This is not a BTC address")
    /// You can't pay an invoice to yourself.
    internal static let s21 = L10n.tr("Localizable", "NewOpError.s21", fallback: "You can't pay an invoice to yourself.")
    /// Scanned text
    internal static let s22 = L10n.tr("Localizable", "NewOpError.s22", fallback: "Scanned text")
    /// Total (Amount + Minimum Fee)
    internal static let s23 = L10n.tr("Localizable", "NewOpError.s23", fallback: "Total (Amount + Minimum Fee)")
    /// Your balance
    internal static let s24 = L10n.tr("Localizable", "NewOpError.s24", fallback: "Your balance")
    /// This is not a BTC address or a lightning invoice. Double-check its source and make sure the address is properly formatted.
    internal static let s25 = L10n.tr("Localizable", "NewOpError.s25", fallback: "This is not a BTC address or a lightning invoice. Double-check its source and make sure the address is properly formatted.")
    /// Your payment was not completed because bitcoin exchange rates changed since you started. Please start a new payment.
    internal static let s26 = L10n.tr("Localizable", "NewOpError.s26", fallback: "Your payment was not completed because bitcoin exchange rates changed since you started. Please start a new payment.")
    /// Please request a new invoice with an expiration time of at least one hour, or try scanning an invoice with a smaller amount.
    internal static let s27 = L10n.tr("Localizable", "NewOpError.s27", fallback: "Please request a new invoice with an expiration time of at least one hour, or try scanning an invoice with a smaller amount.")
    /// This invoice has already been scanned or paid by another wallet. Please, create or request a new one.
    internal static let s28 = L10n.tr("Localizable", "NewOpError.s28", fallback: "This invoice has already been scanned or paid by another wallet. Please, create or request a new one.")
    /// There's no route with enough capacity to make this payment. Please, reach out to our support team and let us know what happened. We'll be happy to help.
    internal static let s29 = L10n.tr("Localizable", "NewOpError.s29", fallback: "There's no route with enough capacity to make this payment. Please, reach out to our support team and let us know what happened. We'll be happy to help.")
    /// This invoice has expired
    internal static let s3 = L10n.tr("Localizable", "NewOpError.s3", fallback: "This invoice has expired")
    /// The amount you are trying too send is too small. It must be greater than %@ satoshis.
    internal static func s30(_ p1: Any) -> String {
      return L10n.tr("Localizable", "NewOpError.s30", String(describing: p1), fallback: "The amount you are trying too send is too small. It must be greater than %@ satoshis.")
    }
    /// Something went wrong, but we don’t know what. Please, reach out to our support team and let us know what happened. We'll be happy to help.
    internal static let s31 = L10n.tr("Localizable", "NewOpError.s31", fallback: "Something went wrong, but we don’t know what. Please, reach out to our support team and let us know what happened. We'll be happy to help.")
    /// This invoice was created by a private node that can't be reached. To reach it, the invoice must include extra data (RouteHints). This issue can only be fixed by the invoice creator.
    internal static let s32 = L10n.tr("Localizable", "NewOpError.s32", fallback: "This invoice was created by a private node that can't be reached. To reach it, the invoice must include extra data (RouteHints). This issue can only be fixed by the invoice creator.")
    /// The receiving wallet can't process Lightning payments right now.
    /// 
    /// Your payment failed immediately, and the funds are in your wallet.
    internal static let s33 = L10n.tr("Localizable", "NewOpError.s33", fallback: "The receiving wallet can't process Lightning payments right now.\n\nYour payment failed immediately, and the funds are in your wallet.")
    /// The bitcoin rates changed
    internal static let s4 = L10n.tr("Localizable", "NewOpError.s4", fallback: "The bitcoin rates changed")
    /// Unable to pay this invoice
    internal static let s5 = L10n.tr("Localizable", "NewOpError.s5", fallback: "Unable to pay this invoice")
    /// This payment needs a longer expiration time
    internal static let s6 = L10n.tr("Localizable", "NewOpError.s6", fallback: "This payment needs a longer expiration time")
    /// This invoice has already been used
    internal static let s7 = L10n.tr("Localizable", "NewOpError.s7", fallback: "This invoice has already been used")
    /// There is no available route
    internal static let s8 = L10n.tr("Localizable", "NewOpError.s8", fallback: "There is no available route")
    /// You don't have enough funds
    internal static let s9 = L10n.tr("Localizable", "NewOpError.s9", fallback: "You don't have enough funds")
  }
  internal enum NewOpLoadingView {
    /// Presentation/Screen/NewOperation/ChildViews/Loading/NewOpLoadingView.swift
    internal static let s1 = L10n.tr("Localizable", "NewOpLoadingView.s1", fallback: "Loading payment details")
  }
  internal enum NewOperationView {
    /// Presentation/Screen/NewOperation/NewOperationView.swift
    internal static func s1(_ p1: Any) -> String {
      return L10n.tr("Localizable", "NewOperationView.s1", String(describing: p1), fallback: "This invoice expires in %@")
    }
    /// This payment will take longer than most lightning payments. Why?
    internal static let s2 = L10n.tr("Localizable", "NewOperationView.s2", fallback: "This payment will take longer than most lightning payments. Why?")
    /// Why?
    internal static let s3 = L10n.tr("Localizable", "NewOperationView.s3", fallback: "Why?")
  }
  internal enum NewOperationViewController {
    /// Presentation/Screen/NewOperation/NewOperationViewController.swift
    internal static let s1 = L10n.tr("Localizable", "NewOperationViewController.s1", fallback: "Send bitcoin")
    /// Pay via lightning
    internal static let s2 = L10n.tr("Localizable", "NewOperationViewController.s2", fallback: "Pay via lightning")
    /// Cancel payment?
    internal static let s3 = L10n.tr("Localizable", "NewOperationViewController.s3", fallback: "Cancel payment?")
    /// Do you want to cancel this payment and go back to the home screen?
    internal static let s4 = L10n.tr("Localizable", "NewOperationViewController.s4", fallback: "Do you want to cancel this payment and go back to the home screen?")
    /// NO
    internal static let s5 = L10n.tr("Localizable", "NewOperationViewController.s5", fallback: "NO")
    /// YES, CANCEL
    internal static let s6 = L10n.tr("Localizable", "NewOperationViewController.s6", fallback: "YES, CANCEL")
    /// Disable security card flag?
    internal static let s7 = L10n.tr("Localizable", "NewOperationViewController.s7", fallback: "Disable security card flag?")
    /// Do you want to deactivate security card flag to complete payment?
    internal static let s8 = L10n.tr("Localizable", "NewOperationViewController.s8", fallback: "Do you want to deactivate security card flag to complete payment?")
    /// YES, DISABLE
    internal static let s9 = L10n.tr("Localizable", "NewOperationViewController.s9", fallback: "YES, DISABLE")
  }
  internal enum NotificationService {
    /// Open the app to claim it
    internal static let fulfillIncomingSwapBody = L10n.tr("Localizable", "NotificationService.fulfillIncomingSwapBody", fallback: "Open the app to claim it")
    /// A lightning payment is pending!
    internal static let fulfillIncomingSwapTitle = L10n.tr("Localizable", "NotificationService.fulfillIncomingSwapTitle", fallback: "A lightning payment is pending!")
    /// %@ sent you %@
    internal static func opFromContactTitle(_ p1: Any, _ p2: Any) -> String {
      return L10n.tr("Localizable", "NotificationService.opFromContactTitle", String(describing: p1), String(describing: p2), fallback: "%@ sent you %@")
    }
    /// %@ received
    internal static func opReceivedTitle(_ p1: Any) -> String {
      return L10n.tr("Localizable", "NotificationService.opReceivedTitle", String(describing: p1), fallback: "%@ received")
    }
    /// %@ sent
    internal static func opSentTitle(_ p1: Any) -> String {
      return L10n.tr("Localizable", "NotificationService.opSentTitle", String(describing: p1), fallback: "%@ sent")
    }
    /// The Bitcoin Network activated Taproot. You can now enjoy cheaper payments.
    internal static let taprootActivatedBody = L10n.tr("Localizable", "NotificationService.taprootActivatedBody", fallback: "The Bitcoin Network activated Taproot. You can now enjoy cheaper payments.")
    /// Taproot is live 🎉
    internal static let taprootActivatedTitle = L10n.tr("Localizable", "NotificationService.taprootActivatedTitle", fallback: "Taproot is live 🎉")
    /// Save with each payment by activating Taproot.
    internal static let taprootPreactivationBody = L10n.tr("Localizable", "NotificationService.taprootPreactivationBody", fallback: "Save with each payment by activating Taproot.")
    /// Level-up your payments
    internal static let taprootPreactivationTitle = L10n.tr("Localizable", "NotificationService.taprootPreactivationTitle", fallback: "Level-up your payments")
    /// NotificationService
    internal static let unknown = L10n.tr("Localizable", "NotificationService.unknown", fallback: "You have a new notification")
  }
  internal enum NotificationsPrimingView {
    /// Presentation/Component/Receive/NotificationsPrimingView.swift
    internal static let s1 = L10n.tr("Localizable", "NotificationsPrimingView.s1", fallback: "Never miss a payment")
    /// Please enable notifications to know when you receive bitcoin.
    internal static let s2 = L10n.tr("Localizable", "NotificationsPrimingView.s2", fallback: "Please enable notifications to know when you receive bitcoin.")
    /// ENABLE NOTIFICATIONS
    internal static let s3 = L10n.tr("Localizable", "NotificationsPrimingView.s3", fallback: "ENABLE NOTIFICATIONS")
    /// SKIP
    internal static let s4 = L10n.tr("Localizable", "NotificationsPrimingView.s4", fallback: "SKIP")
    /// Please enable notifications
    internal static let s5 = L10n.tr("Localizable", "NotificationsPrimingView.s5", fallback: "Please enable notifications")
    /// Lightning payments require you to get notifications.
    internal static let s6 = L10n.tr("Localizable", "NotificationsPrimingView.s6", fallback: "Lightning payments require you to get notifications.")
  }
  internal enum OnChainAdvancedOptionsView {
    /// Presentation/Component/Receive/OnChain/OnChainAdvancedOptionsView.swift
    internal static let header = L10n.tr("Localizable", "OnChainAdvancedOptionsView.header", fallback: "Address settings")
    /// Hide settings
    internal static let hide = L10n.tr("Localizable", "OnChainAdvancedOptionsView.hide", fallback: "Hide settings")
  }
  internal enum OnchainSettings {
    /// Confirm
    internal static let confirm = L10n.tr("Localizable", "OnchainSettings.confirm", fallback: "Confirm")
    /// Some services may label your addresses as invalid.
    internal static let confirmDescription = L10n.tr("Localizable", "OnchainSettings.confirmDescription", fallback: "Some services may label your addresses as invalid.")
    /// Set Taproot as default?
    internal static let confirmTitle = L10n.tr("Localizable", "OnchainSettings.confirmTitle", fallback: "Set Taproot as default?")
    /// Default to Taproot
    internal static let defaultTaproot = L10n.tr("Localizable", "OnchainSettings.defaultTaproot", fallback: "Default to Taproot")
    /// Taproot is a new address type that makes your payments cheaper and less traceable.
    /// 
    /// Many services are not yet compatible with Taproot and may label your addresses as invalid. If you make Taproot the default, you'll need to manually change the address type to Segwit or Legacy every time this happens.
    internal static let learnMore = L10n.tr("Localizable", "OnchainSettings.learnMore", fallback: "Taproot is a new address type that makes your payments cheaper and less traceable.\n\nMany services are not yet compatible with Taproot and may label your addresses as invalid. If you make Taproot the default, you'll need to manually change the address type to Segwit or Legacy every time this happens.")
    /// OnchainSettings
    internal static func timeToActivation(_ p1: Any) -> String {
      return L10n.tr("Localizable", "OnchainSettings.timeToActivation", String(describing: p1), fallback: "Activates in ~%@ hours")
    }
    /// Bitcoin Network
    internal static let title = L10n.tr("Localizable", "OnchainSettings.title", fallback: "Bitcoin Network")
  }
  internal enum OpSubmarineSwapViewBuilder {
    /// Presentation/Screen/NewOperation/SubmarineSwaps/OpSubmarineSwapViewBuilder.swift
    internal static let s1 = L10n.tr("Localizable", "OpSubmarineSwapViewBuilder.s1", fallback: "Public key")
    /// IP Addresses
    internal static let s2 = L10n.tr("Localizable", "OpSubmarineSwapViewBuilder.s2", fallback: "IP Addresses")
  }
  internal enum OpToAddressViewBuilder {
    /// Presentation/Screen/NewOperation/ToAddress/OpToAddressViewBuilder.swift
    internal static let s1 = L10n.tr("Localizable", "OpToAddressViewBuilder.s1", fallback: "Notice:")
    /// Notice: Not enough funds to pay for the optimal network fee. Select a network fee to continue.
    internal static let s2 = L10n.tr("Localizable", "OpToAddressViewBuilder.s2", fallback: "Notice: Not enough funds to pay for the optimal network fee. Select a network fee to continue.")
    /// Notice: Because you are using all your funds, the fee is deducted from the total amount you are sending.
    internal static let s4 = L10n.tr("Localizable", "OpToAddressViewBuilder.s4", fallback: "Notice: Because you are using all your funds, the fee is deducted from the total amount you are sending.")
  }
  internal enum OperationFormatter {
    /// Cancelable
    internal static let cancelable = L10n.tr("Localizable", "OperationFormatter.cancelable", fallback: "Cancelable")
    /// Presentation/OperationFormatter.swift
    internal static let s1 = L10n.tr("Localizable", "OperationFormatter.s1", fallback: "You paid yourself")
    /// %@ paid you
    internal static func s10(_ p1: Any) -> String {
      return L10n.tr("Localizable", "OperationFormatter.s10", String(describing: p1), fallback: "%@ paid you")
    }
    /// You received
    internal static let s2 = L10n.tr("Localizable", "OperationFormatter.s2", fallback: "You received")
    /// You paid
    internal static let s3 = L10n.tr("Localizable", "OperationFormatter.s3", fallback: "You paid")
    /// Confirming
    internal static let s4 = L10n.tr("Localizable", "OperationFormatter.s4", fallback: "Confirming")
    /// Failed
    internal static let s5 = L10n.tr("Localizable", "OperationFormatter.s5", fallback: "Failed")
    /// You paid
    internal static let s6 = L10n.tr("Localizable", "OperationFormatter.s6", fallback: "You paid")
    /// Confirmed
    internal static let s9 = L10n.tr("Localizable", "OperationFormatter.s9", fallback: "Confirmed")
  }
  internal enum OperationTableViewCell {
    /// Presentation/Screen/Home/Cell/Operation/OperationTableViewCell.swift
    internal static let s1 = L10n.tr("Localizable", "OperationTableViewCell.s1", fallback: "From the bitcoin network")
    /// From the lightning network
    internal static let s2 = L10n.tr("Localizable", "OperationTableViewCell.s2", fallback: "From the lightning network")
  }
  internal enum OrderSummaryViewController {
    /// By %@
    internal static func byProvider(_ p1: Any) -> String {
      return L10n.tr("Localizable", "OrderSummaryViewController.byProvider", String(describing: p1), fallback: "By %@")
    }
    /// Card price
    internal static let cardPrice = L10n.tr("Localizable", "OrderSummaryViewController.cardPrice", fallback: "Card price")
    /// EDIT
    internal static let edit = L10n.tr("Localizable", "OrderSummaryViewController.edit", fallback: "EDIT")
    /// GO TO PAYMENT
    internal static let goToPayment = L10n.tr("Localizable", "OrderSummaryViewController.goToPayment", fallback: "GO TO PAYMENT")
    /// Price details
    internal static let priceDetails = L10n.tr("Localizable", "OrderSummaryViewController.priceDetails", fallback: "Price details")
    /// Security card
    internal static let securityCard = L10n.tr("Localizable", "OrderSummaryViewController.securityCard", fallback: "Security card")
    /// Shipping & Taxes
    internal static let shippingAndTaxes = L10n.tr("Localizable", "OrderSummaryViewController.shippingAndTaxes", fallback: "Shipping & Taxes")
    /// Review your order and proceed to payment.
    internal static let subtitle = L10n.tr("Localizable", "OrderSummaryViewController.subtitle", fallback: "Review your order and proceed to payment.")
    /// Order Summary
    internal static let title = L10n.tr("Localizable", "OrderSummaryViewController.title", fallback: "Your order")
    /// Total
    internal static let total = L10n.tr("Localizable", "OrderSummaryViewController.total", fallback: "Total")
  }
  internal enum PayWithMuunViewController {
    /// Amount
    internal static let amount = L10n.tr("Localizable", "PayWithMuunViewController.amount", fallback: "Amount")
    /// Network fee
    internal static let networkFee = L10n.tr("Localizable", "PayWithMuunViewController.networkFee", fallback: "Network fee")
    /// SEND
    internal static let send = L10n.tr("Localizable", "PayWithMuunViewController.send", fallback: "SEND")
    /// Pay with Muun
    internal static let title = L10n.tr("Localizable", "PayWithMuunViewController.title", fallback: "Pay with Muun")
    /// To
    internal static let to = L10n.tr("Localizable", "PayWithMuunViewController.to", fallback: "To")
    /// Total
    internal static let total = L10n.tr("Localizable", "PayWithMuunViewController.total", fallback: "Total")
  }
  internal enum PinPresenter {
    /// Presentation/Screen/Pin/PinPresenter.swift
    internal static let s1 = L10n.tr("Localizable", "PinPresenter.s1", fallback: "Create your PIN")
    /// Confirm your PIN
    internal static let s2 = L10n.tr("Localizable", "PinPresenter.s2", fallback: "Confirm your PIN")
    /// Enter your PIN
    internal static let s3 = L10n.tr("Localizable", "PinPresenter.s3", fallback: "Enter your PIN")
    /// Keep your wallet safe
    internal static let s4 = L10n.tr("Localizable", "PinPresenter.s4", fallback: "Keep your wallet safe")
    /// Enter it again to confirm
    internal static let s5 = L10n.tr("Localizable", "PinPresenter.s5", fallback: "Enter it again to confirm")
  }
  internal enum PinViewController {
    /// Presentation/Screen/Pin/PinViewController.swift
    internal static let s1 = L10n.tr("Localizable", "PinViewController.s1", fallback: "Use your face to unlock Muun")
    /// Use your fingerprint to unlock Muun
    internal static let s2 = L10n.tr("Localizable", "PinViewController.s2", fallback: "Use your fingerprint to unlock Muun")
    /// Unlock muun
    internal static let s3 = L10n.tr("Localizable", "PinViewController.s3", fallback: "Unlock muun")
    /// Invalid PIN.
    internal static let s4 = L10n.tr("Localizable", "PinViewController.s4", fallback: "Invalid PIN.")
    /// Invalid PIN. After %@ more failed attempts, you'll be logged out of your wallet.
    internal static func s5(_ p1: Any) -> String {
      return L10n.tr("Localizable", "PinViewController.s5", String(describing: p1), fallback: "Invalid PIN. After %@ more failed attempts, you'll be logged out of your wallet.")
    }
    /// Pin did not match
    internal static let s6 = L10n.tr("Localizable", "PinViewController.s6", fallback: "Pin did not match")
  }
  internal enum QRCodeWithActionsView {
    /// COPY
    internal static let copy = L10n.tr("Localizable", "QRCodeWithActionsView.copy", fallback: "COPY")
    /// Tap to copy your lightning invoice
    internal static let lightningQRAccessibilityLabel = L10n.tr("Localizable", "QRCodeWithActionsView.lightningQRAccessibilityLabel", fallback: "Tap to copy your lightning invoice")
    /// Tap to copy your bitcoin address
    internal static let onChainQRAccessibilityLabel = L10n.tr("Localizable", "QRCodeWithActionsView.onChainQRAccessibilityLabel", fallback: "Tap to copy your bitcoin address")
    /// Presentation/Component/Receive/QRCodeWithActionsView.swift
    internal static let share = L10n.tr("Localizable", "QRCodeWithActionsView.share", fallback: "SHARE")
    /// Tap to copy your unified URI
    internal static let unifiedQRAccessibilityLabel = L10n.tr("Localizable", "QRCodeWithActionsView.unifiedQRAccessibilityLabel", fallback: "Tap to copy your unified URI")
  }
  internal enum Receive {
    /// Presentation/Screen/Receive/Receive+MoreInfo.swift
    internal static let s1 = L10n.tr("Localizable", "Receive.s1", fallback: "Your bitcoin address")
    /// Your lightning network invoice
    internal static let s2 = L10n.tr("Localizable", "Receive.s2", fallback: "Your lightning network invoice")
    /// Segwit and legacy addresses
    internal static let s3 = L10n.tr("Localizable", "Receive.s3", fallback: "Segwit and legacy addresses")
    /// Segwit and legacy are two different types of bitcoin addresses.
    /// 
    /// Legacy addresses are more widely adopted but create larger transactions. Using them will result in higher fees on your future transactions.
    /// 
    /// To make your transactions more cost-effective, Muun displays Segwit addresses by default. Some services haven't upgraded to Segwit yet. If you are having trouble using a Segwit address, try a legacy address instead.
    internal static let s4 = L10n.tr("Localizable", "Receive.s4", fallback: "Segwit and legacy are two different types of bitcoin addresses.\n\nLegacy addresses are more widely adopted but create larger transactions. Using them will result in higher fees on your future transactions.\n\nTo make your transactions more cost-effective, Muun displays Segwit addresses by default. Some services haven't upgraded to Segwit yet. If you are having trouble using a Segwit address, try a legacy address instead.")
  }
  internal enum ReceiveAmountInputViewController {
    /// CONFIRM AMOUNT
    internal static let confirm = L10n.tr("Localizable", "ReceiveAmountInputViewController.confirm", fallback: "CONFIRM AMOUNT")
    /// Edit amount
    internal static let editAmount = L10n.tr("Localizable", "ReceiveAmountInputViewController.editAmount", fallback: "Edit amount")
    /// REMOVE AMOUNT
    internal static let remove = L10n.tr("Localizable", "ReceiveAmountInputViewController.remove", fallback: "REMOVE AMOUNT")
    /// Presentation/Screen/Receive/ReceiveAmountInputViewController.swift
    internal static let titleLightning = L10n.tr("Localizable", "ReceiveAmountInputViewController.titleLightning", fallback: "Edit Invoice Amount")
    /// Edit Address Amount
    internal static let titleOnChain = L10n.tr("Localizable", "ReceiveAmountInputViewController.titleOnChain", fallback: "Edit Address Amount")
    /// AMOUNT IS TOO BIG
    internal static let tooBig = L10n.tr("Localizable", "ReceiveAmountInputViewController.tooBig", fallback: "AMOUNT IS TOO BIG")
    /// AMOUNT IS TOO SMALL
    internal static let tooSmall = L10n.tr("Localizable", "ReceiveAmountInputViewController.tooSmall", fallback: "AMOUNT IS TOO SMALL")
  }
  internal enum ReceiveFormatSettingDropdownView {
    /// Bitcoin
    internal static let bitcoinCurrentValue = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.BitcoinCurrentValue", fallback: "Bitcoin")
    /// When receiving funds, you have to choose between using the Bitcoin Network or the Lightning Network. In the future, you won’t need to do it anymore (learn more).
    internal static let description = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.description", fallback: "When receiving funds, you have to choose between using the Bitcoin Network or the Lightning Network. In the future, you won’t need to do it anymore (learn more).")
    /// https://bitcoinqr.dev/
    internal static let learnMoreLink = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.learnMoreLink", fallback: "https://bitcoinqr.dev/")
    /// learn more
    internal static let learnMoreUnderline = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.learnMoreUnderline", fallback: "learn more")
    /// Lightning
    internal static let lightningCurrentValue = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.LightningCurrentValue", fallback: "Lightning")
    /// Choose your receiving protocol
    internal static let receiveFormatActionSheetTitle = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.ReceiveFormatActionSheetTitle", fallback: "Choose your receiving protocol")
    /// Default to show a bitcoin address. The most widely accepted and reliable way of transacting in bitcoin.
    internal static let receiveFormatBTCDescription = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.ReceiveFormatBTCDescription", fallback: "Default to show a bitcoin address. The most widely accepted and reliable way of transacting in bitcoin.")
    /// Bitcoin first
    internal static let receiveFormatBTCOption = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.ReceiveFormatBTCOption", fallback: "Bitcoin first")
    /// Default to show a lightning invoice. Lightning payments can be faster and cheaper, but some services don't support them yet.
    internal static let receiveFormatLNDescription = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.ReceiveFormatLNDescription", fallback: "Default to show a lightning invoice. Lightning payments can be faster and cheaper, but some services don't support them yet.")
    /// Lightning first
    internal static let receiveFormatLNOption = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.ReceiveFormatLNOption", fallback: "Lightning first")
    /// 🧪 Experimental. Default to a unified QR code that encodes both a bitcoin address and a lightning invoice. Many services don’t support this unified format yet.
    internal static let receiveFormatUnifiedDescription = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.ReceiveFormatUnifiedDescription", fallback: "🧪 Experimental. Default to a unified QR code that encodes both a bitcoin address and a lightning invoice. Many services don’t support this unified format yet.")
    /// Experimental.
    internal static let receiveFormatUnifiedDescriptionUnderline = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.ReceiveFormatUnifiedDescriptionUnderline", fallback: "Experimental.")
    /// Unified
    internal static let receiveFormatUnifiedOption = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.ReceiveFormatUnifiedOption", fallback: "Unified")
    /// ReceiveFormatSettingDropdownView
    internal static let title = L10n.tr("Localizable", "ReceiveFormatSettingDropdownView.title", fallback: "Receiving protocol")
  }
  internal enum ReceiveInLightningView {
    /// Generating invoice
    internal static let loading = L10n.tr("Localizable", "ReceiveInLightningView.loading", fallback: "Generating invoice")
    /// Presentation/Component/Receive/ReceiveInLightningView.swift
    internal static func s1(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ReceiveInLightningView.s1", String(describing: p1), fallback: "This invoice will expire in %@. Create another")
    }
    /// Create another
    internal static let s2 = L10n.tr("Localizable", "ReceiveInLightningView.s2", fallback: "Create another")
    /// This invoice expired before the payment was made. Please, create or request a new one.
    internal static let s5 = L10n.tr("Localizable", "ReceiveInLightningView.s5", fallback: "This invoice expired before the payment was made. Please, create or request a new one.")
    /// CREATE INVOICE
    internal static let s6 = L10n.tr("Localizable", "ReceiveInLightningView.s6", fallback: "CREATE INVOICE")
    /// Your wallet is temporarily unable to receive Lightning payments due to the high congestion of the Bitcoin Network.
    /// 
    /// To receive a payment, please switch to the Bitcoin tab.
    internal static let s7 = L10n.tr("Localizable", "ReceiveInLightningView.s7", fallback: "Your wallet is temporarily unable to receive Lightning payments due to the high congestion of the Bitcoin Network.\n\nTo receive a payment, please switch to the Bitcoin tab.")
  }
  internal enum ReceiveOnChainView {
    /// Presentation/Component/Receive/ReceiveOnChainView.swift
    internal static let s1 = L10n.tr("Localizable", "ReceiveOnChainView.s1", fallback: "Bitcoin legacy address")
    /// Switch to legacy addresses
    internal static let s4 = L10n.tr("Localizable", "ReceiveOnChainView.s4", fallback: "Switch to legacy addresses")
    /// Switch to Segwit addresses
    internal static let s5 = L10n.tr("Localizable", "ReceiveOnChainView.s5", fallback: "Switch to Segwit addresses")
    /// Having trouble using this address?
    /// Switch to legacy addresses
    internal static let s6 = L10n.tr("Localizable", "ReceiveOnChainView.s6", fallback: "Having trouble using this address?\nSwitch to legacy addresses")
  }
  internal enum ReceivePresenter {
    /// Presentation/Screen/Receive/ReceivePresenter.swift
    internal static func s1(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ReceivePresenter.s1", String(describing: p1), fallback: "%@ received")
    }
  }
  internal enum ReceiveUnifiedView {
    /// Your wallet is temporarily unable to receive Lightning payments due to the high congestion of the Bitcoin Network.
    /// 
    /// To receive a payment, please visit Settings > Lightning Network and set Bitcoin as your receiving protocol.
    internal static let highFeesMessage = L10n.tr("Localizable", "ReceiveUnifiedView.highFeesMessage", fallback: "Your wallet is temporarily unable to receive Lightning payments due to the high congestion of the Bitcoin Network.\n\nTo receive a payment, please visit Settings > Lightning Network and set Bitcoin as your receiving protocol.")
    /// Presentation/Component/Receive/ReceiveUnifiedView.swift
    internal static let loading = L10n.tr("Localizable", "ReceiveUnifiedView.loading", fallback: "Generating QR code")
  }
  internal enum ReceiveViewController {
    /// Your bitcoin address
    internal static let detailedURIBTCTitle = L10n.tr("Localizable", "ReceiveViewController.detailedURIBTCTitle", fallback: "Your bitcoin address")
    /// 🧪 Unified QR codes are experimental (learn more)
    internal static let detailedURIDisclaimer = L10n.tr("Localizable", "ReceiveViewController.detailedURIDisclaimer", fallback: "🧪 Unified QR codes are experimental (learn more)")
    /// Your lightning invoice
    internal static let detailedURILNTitle = L10n.tr("Localizable", "ReceiveViewController.detailedURILNTitle", fallback: "Your lightning invoice")
    /// Exchange rates are still loading. Please try again.
    internal static let ratesUnavailable = L10n.tr("Localizable", "ReceiveViewController.ratesUnavailable", fallback: "Exchange rates are still loading. Please try again.")
    /// Receive Bitcoin
    internal static let receiveBitcoin = L10n.tr("Localizable", "ReceiveViewController.receiveBitcoin", fallback: "Receive Bitcoin")
    /// Presentation/Screen/Receive/ReceiveViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ReceiveViewController.s1", fallback: "Bitcoin")
    /// Lightning
    internal static let s2 = L10n.tr("Localizable", "ReceiveViewController.s2", fallback: "Lightning")
    /// Receive
    internal static let s3 = L10n.tr("Localizable", "ReceiveViewController.s3", fallback: "Receive")
    /// Copied to clipboard
    internal static let s4 = L10n.tr("Localizable", "ReceiveViewController.s4", fallback: "Copied to clipboard")
    /// Copied to clipboard. This invoice expires in %@.
    internal static func s5(_ p1: Any) -> String {
      return L10n.tr("Localizable", "ReceiveViewController.s5", String(describing: p1), fallback: "Copied to clipboard. This invoice expires in %@.")
    }
  }
  internal enum ReceivingNodeDetailsViewController {
    /// OPEN IN NODE EXPLORER
    internal static let openInNodeExplorer = L10n.tr("Localizable", "ReceivingNodeDetailsViewController.openInNodeExplorer", fallback: "OPEN IN NODE EXPLORER")
    /// Public key
    internal static let publicKey = L10n.tr("Localizable", "ReceivingNodeDetailsViewController.publicKey", fallback: "Public key")
    /// Receiving node details
    internal static let title = L10n.tr("Localizable", "ReceivingNodeDetailsViewController.title", fallback: "Receiving node details")
  }
  internal enum Recover {
    /// Presentation/Screen/RecoverWallet/Recover+MoreInfo.swift
    internal static let s1 = L10n.tr("Localizable", "Recover.s1", fallback: "What is the Recovery Code?")
    /// Forgotten passwords
    internal static let s2 = L10n.tr("Localizable", "Recover.s2", fallback: "Forgotten passwords")
    /// It is a set of randomly-generated characters and the only way to log in if you forgot your password.
    /// You set it up on %@ and most likely wrote it on a paper.
    internal static func s3(_ p1: Any) -> String {
      return L10n.tr("Localizable", "Recover.s3", String(describing: p1), fallback: "It is a set of randomly-generated characters and the only way to log in if you forgot your password.\nYou set it up on %@ and most likely wrote it on a paper.")
    }
    /// It is a set of randomly-generated characters and the only way to log in if you forgot your password.
    internal static let s4 = L10n.tr("Localizable", "Recover.s4", fallback: "It is a set of randomly-generated characters and the only way to log in if you forgot your password.")
    /// Muun doesn't keep a copy of your password, so it can't be reset.
    /// Try to remember it. You chose it on %@
    internal static func s5(_ p1: Any) -> String {
      return L10n.tr("Localizable", "Recover.s5", String(describing: p1), fallback: "Muun doesn't keep a copy of your password, so it can't be reset.\nTry to remember it. You chose it on %@")
    }
    /// Muun doesn't keep a copy of your password, so it can't be reset.
    /// Try to remember it.
    internal static let s6 = L10n.tr("Localizable", "Recover.s6", fallback: "Muun doesn't keep a copy of your password, so it can't be reset.\nTry to remember it.")
  }
  internal enum RecoveryCodeMissingView {
    /// Presentation/Screen/Settings/ChangePassword/RecoveryCodeMissing/RecoveryCodeMissingView.swift
    internal static let s1 = L10n.tr("Localizable", "RecoveryCodeMissingView.s1", fallback: "SET UP RECOVERY CODE")
    /// Recovery code missing
    internal static let s2 = L10n.tr("Localizable", "RecoveryCodeMissingView.s2", fallback: "Recovery code missing")
    /// To change your password you first need to set up your Recovery Code.
    internal static let s3 = L10n.tr("Localizable", "RecoveryCodeMissingView.s3", fallback: "To change your password you first need to set up your Recovery Code.")
  }
  internal enum RecoveryCodePrimingViewController {
    /// Presentation/Screen/SecurityCenter/SetupRecoveryCode/Priming/RecoveryCodePrimingViewController.swift
    internal static let s1 = L10n.tr("Localizable", "RecoveryCodePrimingViewController.s1", fallback: "START")
    /// Failed to create the backup
    internal static let s2 = L10n.tr("Localizable", "RecoveryCodePrimingViewController.s2", fallback: "Failed to create the backup")
    /// You are about to create an encrypted backup of your private key. To save it, you need an internet connection.
    /// 
    /// Please check your connection and try again.
    internal static let s3 = L10n.tr("Localizable", "RecoveryCodePrimingViewController.s3", fallback: "You are about to create an encrypted backup of your private key. To save it, you need an internet connection.\n\nPlease check your connection and try again.")
    /// Retry
    internal static let s4 = L10n.tr("Localizable", "RecoveryCodePrimingViewController.s4", fallback: "Retry")
    /// Cancel
    internal static let s5 = L10n.tr("Localizable", "RecoveryCodePrimingViewController.s5", fallback: "Cancel")
  }
  internal enum RecoveryToolViewController {
    /// Presentation/Screen/SecurityCenter/EmergencyKit/RecoveryTool/RecoveryToolViewController.swift
    internal static let s1 = L10n.tr("Localizable", "RecoveryToolViewController.s1", fallback: "Recover your funds")
    /// Use the Recovery Tool to retrieve your money
    internal static let s2 = L10n.tr("Localizable", "RecoveryToolViewController.s2", fallback: "Use the Recovery Tool to retrieve your money")
    /// In a scenario where Muun is unavailable, this is the way to reclaim all your money without the collaboration of our servers.
    internal static let s3 = L10n.tr("Localizable", "RecoveryToolViewController.s3", fallback: "In a scenario where Muun is unavailable, this is the way to reclaim all your money without the collaboration of our servers.")
    /// Use your encrypted Private Keys, your Recovery Code and the Recovery Tool to retrieve your funds.
    internal static let s4 = L10n.tr("Localizable", "RecoveryToolViewController.s4", fallback: "Use your encrypted Private Keys, your Recovery Code and the Recovery Tool to retrieve your funds.")
    /// You can find our Recovery Tool and the instructions for this process at https://github.com/muun/recovery
    internal static let s5 = L10n.tr("Localizable", "RecoveryToolViewController.s5", fallback: "You can find our Recovery Tool and the instructions for this process at https://github.com/muun/recovery")
  }
  internal enum RequestCloudFeedbackView {
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Share/RequestCloudFeedbackView.swift
    internal static let title = L10n.tr("Localizable", "RequestCloudFeedbackView.title", fallback: "Thank you for your feedback!")
  }
  internal enum RequestCloudView {
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Share/RequestCloudView.swift
    internal static let description = L10n.tr("Localizable", "RequestCloudView.description", fallback: "We plan to support more cloud services. Which one would you like to see added?")
    /// SEND FEEDBACK
    internal static let send = L10n.tr("Localizable", "RequestCloudView.send", fallback: "SEND FEEDBACK")
  }
  internal enum SaveEmergencyKitOptionView {
    /// Tell us which cloud service you would like us to support.
    internal static let anotherCloudDescription = L10n.tr("Localizable", "SaveEmergencyKitOptionView.anotherCloudDescription", fallback: "Tell us which cloud service you would like us to support.")
    /// Suggest another cloud
    internal static let anotherCloudTitle = L10n.tr("Localizable", "SaveEmergencyKitOptionView.anotherCloudTitle", fallback: "Suggest another cloud")
    /// Use your Google account to save and access your Kit.
    internal static let driveDescription = L10n.tr("Localizable", "SaveEmergencyKitOptionView.driveDescription", fallback: "Use your Google account to save and access your Kit.")
    /// SaveEmergencyKitOptionView.swift
    internal static let driveTitle = L10n.tr("Localizable", "SaveEmergencyKitOptionView.driveTitle", fallback: "Save to Drive")
    /// Use your Apple account to save and access your Kit.
    internal static let icloudDescription = L10n.tr("Localizable", "SaveEmergencyKitOptionView.icloudDescription", fallback: "Use your Apple account to save and access your Kit.")
    /// Enable iCloud on your phone settings to export your Kit.
    internal static let icloudDisabledDescription = L10n.tr("Localizable", "SaveEmergencyKitOptionView.icloudDisabledDescription", fallback: "Enable iCloud on your phone settings to export your Kit.")
    /// Save to iCloud
    internal static let icloudTitle = L10n.tr("Localizable", "SaveEmergencyKitOptionView.icloudTitle", fallback: "Save to iCloud")
    /// Not enabled
    internal static let notEnabled = L10n.tr("Localizable", "SaveEmergencyKitOptionView.notEnabled", fallback: "Not enabled")
    /// OPEN IN DRIVE
    internal static let openInDrive = L10n.tr("Localizable", "SaveEmergencyKitOptionView.openInDrive", fallback: "OPEN IN DRIVE")
    /// OPEN IN ICLOUD
    internal static let openInICloud = L10n.tr("Localizable", "SaveEmergencyKitOptionView.openInICloud", fallback: "OPEN IN ICLOUD")
    /// Recommended
    internal static let recommended = L10n.tr("Localizable", "SaveEmergencyKitOptionView.recommended", fallback: "Recommended")
    /// You saved your Kit to Google Drive. Before you go, find it and take a good look inside. Make sure you can do this in the future.
    internal static let verifyDescriptionDrive = L10n.tr("Localizable", "SaveEmergencyKitOptionView.verifyDescriptionDrive", fallback: "You saved your Kit to Google Drive. Before you go, find it and take a good look inside. Make sure you can do this in the future.")
    /// You saved your Kit to iCloud. Before you go, find it and take a good look inside. Make sure you can do this in the future.
    internal static let verifyDescriptionICloud = L10n.tr("Localizable", "SaveEmergencyKitOptionView.verifyDescriptionICloud", fallback: "You saved your Kit to iCloud. Before you go, find it and take a good look inside. Make sure you can do this in the future.")
    /// Verify your Emergency Kit
    internal static let verifyTitle = L10n.tr("Localizable", "SaveEmergencyKitOptionView.verifyTitle", fallback: "Verify your Emergency Kit")
  }
  internal enum ScanQRViewController {
    /// Presentation/Screen/NewOperation/ScanQR/ScanQRViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ScanQRViewController.s1", fallback: "ENTER TEXT ADDRESS")
    /// SEND TO ADDRESS IN CLIPBOARD
    internal static let s2 = L10n.tr("Localizable", "ScanQRViewController.s2", fallback: "SEND TO ADDRESS IN CLIPBOARD")
    /// Send bitcoin
    internal static let s3 = L10n.tr("Localizable", "ScanQRViewController.s3", fallback: "Send bitcoin")
    /// Scan a bitcoin or lightning QR code
    internal static let s4 = L10n.tr("Localizable", "ScanQRViewController.s4", fallback: "Scan a bitcoin or lightning QR code")
    /// Enable your camera to scan QR codes with addresses or invoices
    internal static let s5 = L10n.tr("Localizable", "ScanQRViewController.s5", fallback: "Enable your camera to scan QR codes with addresses or invoices")
    /// Scan a bitcoin or
    /// lightning QR code
    internal static let s6 = L10n.tr("Localizable", "ScanQRViewController.s6", fallback: "Scan a bitcoin or\nlightning QR code")
    /// USE LNURL LINK IN CLIPBOARD
    internal static let s7 = L10n.tr("Localizable", "ScanQRViewController.s7", fallback: "USE LNURL LINK IN CLIPBOARD")
  }
  internal enum SecurityCardConnectingOverlayView {
    /// Connecting to %@
    internal static func connectingTo(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SecurityCardConnectingOverlayView.connectingTo", String(describing: p1), fallback: "Connecting to %@")
    }
  }
  internal enum SecurityCardFullSpecsViewController {
    /// Arrives in
    internal static let arrivesIn = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.arrivesIn", fallback: "Arrives in")
    /// Data wiping
    internal static let dataWiping = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.dataWiping", fallback: "Data wiping")
    /// Delivery
    internal static let delivery = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.delivery", fallback: "Delivery")
    /// Firmware
    internal static let firmware = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.firmware", fallback: "Firmware")
    /// Designed by Muun
    internal static let firmwareDesignedByMuun = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.firmwareDesignedByMuun", fallback: "Designed by Muun")
    /// <p>The firmware is the core software that governs your card's behavior. Built and maintained by Muun.</p><p>It's open source, publicly available for review. Find it and more information on <a href="%@">GitHub</a>.</p>
    internal static func firmwareInfoHTMLFormat(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SecurityCardFullSpecsViewController.firmwareInfoHTMLFormat", String(describing: p1), fallback: "<p>The firmware is the core software that governs your card's behavior. Built and maintained by Muun.</p><p>It's open source, publicly available for review. Find it and more information on <a href=\"%@\">GitHub</a>.</p>")
    }
    /// From
    internal static let from = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.from", fallback: "From")
    /// %@
    /// mm
    internal static func heightFormat(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SecurityCardFullSpecsViewController.heightFormat", String(describing: p1), fallback: "%@\nmm")
    }
    /// Material
    internal static let material = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.material", fallback: "Material")
    /// %@mm
    internal static func mmFormat(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SecurityCardFullSpecsViewController.mmFormat", String(describing: p1), fallback: "%@mm")
    }
    /// Packaging
    internal static let packaging = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.packaging", fallback: "Packaging")
    /// Tamper resistant
    internal static let packagingTamperResistant = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.packagingTamperResistant", fallback: "Tamper resistant")
    /// Secure element
    internal static let secureElement = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.secureElement", fallback: "Secure element")
    /// <p>The secure element is a tamper-resistant chip that stores your private keys.<br/>It's certified under EAL (Evaluation Assurance Level) standards.</p><p>• EAL5+ provides high assurance with semi-formal design verification.<br/>• EAL6+ adds formal methods for even stronger protection.</p><p>Higher EAL ratings mean more rigorous testing and better security guarantees.</p>
    internal static let secureElementInfoHTML = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.secureElementInfoHTML", fallback: "<p>The secure element is a tamper-resistant chip that stores your private keys.<br/>It's certified under EAL (Evaluation Assurance Level) standards.</p><p>• EAL5+ provides high assurance with semi-formal design verification.<br/>• EAL6+ adds formal methods for even stronger protection.</p><p>Higher EAL ratings mean more rigorous testing and better security guarantees.</p>")
    /// Security
    internal static let security = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.security", fallback: "Security")
    /// Shipped by
    internal static let shippedBy = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.shippedBy", fallback: "Shipped by")
    /// Shipping data
    internal static let shippingData = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.shippingData", fallback: "Shipping data")
    /// <p>To ship your card, the provider needs your address. Each provider has its own policy on how long they keep that data.</p><p>Some providers delete your shipping information automatically (90 or 180 days after your order ships).<br/>Others follow GDPR or similar regulations, or delete it upon request.</p><p>Muun never sees or stores your personal information.</p>
    internal static let shippingDataInfoHTML = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.shippingDataInfoHTML", fallback: "<p>To ship your card, the provider needs your address. Each provider has its own policy on how long they keep that data.</p><p>Some providers delete your shipping information automatically (90 or 180 days after your order ships).<br/>Others follow GDPR or similar regulations, or delete it upon request.</p><p>Muun never sees or stores your personal information.</p>")
    /// Varies by provider
    internal static let shippingDataVariesByProvider = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.shippingDataVariesByProvider", fallback: "Varies by provider")
    /// Specifications
    internal static let specifications = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.specifications", fallback: "Specifications")
    /// Thickness
    internal static let thickness = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.thickness", fallback: "Thickness")
    /// Weight
    internal static let weight = L10n.tr("Localizable", "SecurityCardFullSpecsViewController.weight", fallback: "Weight")
    /// %@g
    internal static func weightFormat(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SecurityCardFullSpecsViewController.weightFormat", String(describing: p1), fallback: "%@g")
    }
  }
  internal enum SecurityCardPriceFooterView {
    /// Security Card Price Footer
    internal static func shippingAndTaxes(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SecurityCardPriceFooterView.shippingAndTaxes", String(describing: p1), fallback: "+ %@ shipping & taxes")
    }
  }
  internal enum SecurityCardProviderData {
    /// Constellations are officially recognized patterns of stars in the night sky that form recognizable shapes, figures, or outlines.
    internal static let constellationsDescription = L10n.tr("Localizable", "SecurityCardProviderData.constellationsDescription", fallback: "Constellations are officially recognized patterns of stars in the night sky that form recognizable shapes, figures, or outlines.")
    /// Numbers are mathematical objects used for counting, measuring, and labeling, with primary types including natural numbers (1, 2, 3…), whole numbers, and integers.
    internal static let numbersDescription = L10n.tr("Localizable", "SecurityCardProviderData.numbersDescription", fallback: "Numbers are mathematical objects used for counting, measuring, and labeling, with primary types including natural numbers (1, 2, 3…), whole numbers, and integers.")
    /// There are eight officially recognized planets in our solar system, orbiting the Sun in this order: Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, and Neptune.
    internal static let planetsDescription = L10n.tr("Localizable", "SecurityCardProviderData.planetsDescription", fallback: "There are eight officially recognized planets in our solar system, orbiting the Sun in this order: Mercury, Venus, Earth, Mars, Jupiter, Saturn, Uranus, and Neptune.")
  }
  internal enum SecurityCardProviderInfoModal {
    /// Close
    internal static let closeAccessibilityLabel = L10n.tr("Localizable", "SecurityCardProviderInfoModal.closeAccessibilityLabel", fallback: "Close")
    /// Connected to %@
    internal static func connectedTo(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SecurityCardProviderInfoModal.connectedTo", String(describing: p1), fallback: "Connected to %@")
    }
    /// No personal information is ever associated with your Muun wallet.
    internal static let privacyDisclaimer = L10n.tr("Localizable", "SecurityCardProviderInfoModal.privacyDisclaimer", fallback: "No personal information is ever associated with your Muun wallet.")
  }
  internal enum SecurityCardProviderPillView {
    /// Shows information about the provider.
    internal static let accessibilityHint = L10n.tr("Localizable", "SecurityCardProviderPillView.accessibilityHint", fallback: "Shows information about the provider.")
  }
  internal enum SecurityCards {
    /// %1$@–%2$@ days
    internal static func deliveryDaysRange(_ p1: Any, _ p2: Any) -> String {
      return L10n.tr("Localizable", "SecurityCards.deliveryDaysRange", String(describing: p1), String(describing: p2), fallback: "%1$@–%2$@ days")
    }
    /// Metal
    internal static let materialMetal = L10n.tr("Localizable", "SecurityCards.materialMetal", fallback: "Metal")
    /// Plastic
    internal static let materialPlastic = L10n.tr("Localizable", "SecurityCards.materialPlastic", fallback: "Plastic")
    /// EAL 5
    internal static let secureElementEal5 = L10n.tr("Localizable", "SecurityCards.secureElementEal5", fallback: "EAL 5")
    /// EAL 5+
    internal static let secureElementEal5Plus = L10n.tr("Localizable", "SecurityCards.secureElementEal5Plus", fallback: "EAL 5+")
    /// EAL 6
    internal static let secureElementEal6 = L10n.tr("Localizable", "SecurityCards.secureElementEal6", fallback: "EAL 6")
    /// EAL 6+
    internal static let secureElementEal6Plus = L10n.tr("Localizable", "SecurityCards.secureElementEal6Plus", fallback: "EAL 6+")
    /// —
    internal static let specUnknown = L10n.tr("Localizable", "SecurityCards.specUnknown", fallback: "—")
  }
  internal enum SecurityCardsOnboarding {
    /// Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec lacinia tincidunt neque vitae volutpat.
    internal static let slide1Description = L10n.tr("Localizable", "SecurityCardsOnboarding.slide1Description", fallback: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec lacinia tincidunt neque vitae volutpat.")
    /// One document
    internal static let slide1Title = L10n.tr("Localizable", "SecurityCardsOnboarding.slide1Title", fallback: "One document")
    /// Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec lacinia tincidunt neque vitae volutpat.
    internal static let slide2Description = L10n.tr("Localizable", "SecurityCardsOnboarding.slide2Description", fallback: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec lacinia tincidunt neque vitae volutpat.")
    /// Stored online
    internal static let slide2Title = L10n.tr("Localizable", "SecurityCardsOnboarding.slide2Title", fallback: "Stored online")
    /// Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec lacinia tincidunt neque vitae volutpat.
    internal static let slide3Description = L10n.tr("Localizable", "SecurityCardsOnboarding.slide3Description", fallback: "Lorem ipsum dolor sit amet, consectetur adipiscing elit. Donec lacinia tincidunt neque vitae volutpat.")
    /// Curated for you
    internal static let slide3Title = L10n.tr("Localizable", "SecurityCardsOnboarding.slide3Title", fallback: "Curated for you")
    /// SecurityCardsOnboarding
    internal static let title = L10n.tr("Localizable", "SecurityCardsOnboarding.title", fallback: "Security Cards")
  }
  internal enum SecurityCenter {
    /// You have complete, undisputed ownership of your bitcoin.
    internal static let ekSuccessDescription = L10n.tr("Localizable", "SecurityCenter.EKSuccessDescription", fallback: "You have complete, undisputed ownership of your bitcoin.")
    /// Presentation/Screen/SecurityCenter/SecurityCenter+ActionCard.swift
    internal static let s1 = L10n.tr("Localizable", "SecurityCenter.s1", fallback: "You exported your keys")
    /// There was a connectivity issue and the operation timed out. Please try again.
    internal static let s10 = L10n.tr("Localizable", "SecurityCenter.s10", fallback: "There was a connectivity issue and the operation timed out. Please try again.")
    /// GO BACK TO HOME
    internal static let s11 = L10n.tr("Localizable", "SecurityCenter.s11", fallback: "GO BACK TO HOME")
    /// Success!
    internal static let s12 = L10n.tr("Localizable", "SecurityCenter.s12", fallback: "Success!")
    /// Presentation/Screen/SecurityCenter/SecurityCenter+MoreInfo.swift
    internal static let s13 = L10n.tr("Localizable", "SecurityCenter.s13", fallback: "Why can't the password be reset?")
    /// What is the Recovery Code?
    internal static let s14 = L10n.tr("Localizable", "SecurityCenter.s14", fallback: "What is the Recovery Code?")
    /// Muun doesn't keep a copy of this code
    internal static let s15 = L10n.tr("Localizable", "SecurityCenter.s15", fallback: "Muun doesn't keep a copy of this code")
    /// How will Muun use my email?
    internal static let s16 = L10n.tr("Localizable", "SecurityCenter.s16", fallback: "How will Muun use my email?")
    /// Your password is used to encrypt your wallet backup, so nobody without the password can access it — not even Muun. If you lose your original password, the backup is impossible to decrypt and restore.
    internal static let s17 = L10n.tr("Localizable", "SecurityCenter.s17", fallback: "Your password is used to encrypt your wallet backup, so nobody without the password can access it — not even Muun. If you lose your original password, the backup is impossible to decrypt and restore.")
    /// It is a set of randomly-generated characters.
    /// 
    /// We use the Recovery Code to create an encrypted backup of your Personal Key in case you forget your password. You can access your wallet using this backup and your code.
    /// 
    /// We do not keep a copy of this code, so write it down on paper and keep it safe.
    internal static let s18 = L10n.tr("Localizable", "SecurityCenter.s18", fallback: "It is a set of randomly-generated characters.\n\nWe use the Recovery Code to create an encrypted backup of your Personal Key in case you forget your password. You can access your wallet using this backup and your code.\n\nWe do not keep a copy of this code, so write it down on paper and keep it safe.")
    /// Muun will send you an email every time somebody tries to access your wallet, asking for your authorization. This protects you from people (or computers) attempting to guess your password, and alerts you if somebody tries.
    internal static let s19 = L10n.tr("Localizable", "SecurityCenter.s19", fallback: "Muun will send you an email every time somebody tries to access your wallet, asking for your authorization. This protects you from people (or computers) attempting to guess your password, and alerts you if somebody tries.")
    /// Recovery tool
    internal static let s2 = L10n.tr("Localizable", "SecurityCenter.s2", fallback: "Recovery tool")
    /// Is cloud storage safe?
    internal static let s20 = L10n.tr("Localizable", "SecurityCenter.s20", fallback: "Is cloud storage safe?")
    /// Data inside your Emergency Kit is securely encrypted with your Recovery Code. Without access to that code, the Kit is harmless.
    /// 
    /// Since your Recovery Code is written in paper, you can save your Emergency Kit in the cloud without risk. It will be safe and available in the long term.
    internal static let s21 = L10n.tr("Localizable", "SecurityCenter.s21", fallback: "Data inside your Emergency Kit is securely encrypted with your Recovery Code. Without access to that code, the Kit is harmless.\n\nSince your Recovery Code is written in paper, you can save your Emergency Kit in the cloud without risk. It will be safe and available in the long term.")
    /// Create an Emergency Kit
    internal static let s3 = L10n.tr("Localizable", "SecurityCenter.s3", fallback: "Create an Emergency Kit")
    /// Download the data you need to recover your money without using Muun.
    internal static let s4 = L10n.tr("Localizable", "SecurityCenter.s4", fallback: "Download the data you need to recover your money without using Muun.")
    /// You created an Emergency Kit
    internal static let s5 = L10n.tr("Localizable", "SecurityCenter.s5", fallback: "You created an Emergency Kit")
    /// Follow the instructions in the Kit you saved to recover your money without using Muun.
    internal static let s6 = L10n.tr("Localizable", "SecurityCenter.s6", fallback: "Follow the instructions in the Kit you saved to recover your money without using Muun.")
    /// You wrote down your Private Keys. Use them with your Recovery Code and the Recovery Tool to recover your money without using Muun.
    internal static let s7 = L10n.tr("Localizable", "SecurityCenter.s7", fallback: "You wrote down your Private Keys. Use them with your Recovery Code and the Recovery Tool to recover your money without using Muun.")
    /// Presentation/Screen/SecurityCenter/SecurityCenter+Feedback.swift
    internal static let s8 = L10n.tr("Localizable", "SecurityCenter.s8", fallback: "EXCELLENT")
    /// Something went wrong
    internal static let s9 = L10n.tr("Localizable", "SecurityCenter.s9", fallback: "Something went wrong")
    internal enum TaprootActivated {
      /// You can now send and receive payments using Taproot addresses. Your payments will be cheaper and less traceable.
      internal static let description = L10n.tr("Localizable", "SecurityCenter.taprootActivated.description", fallback: "You can now send and receive payments using Taproot addresses. Your payments will be cheaper and less traceable.")
      /// You're ready for Taproot!
      internal static let title = L10n.tr("Localizable", "SecurityCenter.taprootActivated.title", fallback: "You're ready for Taproot!")
    }
    internal enum TaprootActivationCountdown {
      /// When the Bitcoin Network mines block 709,632 Taproot will activate globally.
      /// 
      /// To protect you from potential blockchain reorganizations, you'll be able to start using Taproot addresses %1@ blocks later.
      /// 
      /// We have %2@ blocks to go!
      internal static func description(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "SecurityCenter.taprootActivationCountdown.description", String(describing: p1), String(describing: p2), fallback: "When the Bitcoin Network mines block 709,632 Taproot will activate globally.\n\nTo protect you from potential blockchain reorganizations, you'll be able to start using Taproot addresses %1@ blocks later.\n\nWe have %2@ blocks to go!")
      }
      /// It's the final countdown!
      internal static let title = L10n.tr("Localizable", "SecurityCenter.taprootActivationCountdown.title", fallback: "It's the final countdown!")
    }
    internal enum TaprootPreactivated {
      /// In %@ blocks (~%@ hours), the Bitcoin Network will activate Taproot globally.
      /// 
      /// When this happens, you'll be able to receive funds in Taproot addresses.
      internal static func description(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "SecurityCenter.taprootPreactivated.description", String(describing: p1), String(describing: p2), fallback: "In %@ blocks (~%@ hours), the Bitcoin Network will activate Taproot globally.\n\nWhen this happens, you'll be able to receive funds in Taproot addresses.")
      }
    }
  }
  internal enum SecurityCenterPresenter {
    /// Presentation/Screen/SecurityCenter/SecurityCenterPresenter.swift
    internal static let s1 = L10n.tr("Localizable", "SecurityCenterPresenter.s1", fallback: "Your wallet is not backed up")
    /// You're one step away from a complete setup
    internal static let s2 = L10n.tr("Localizable", "SecurityCenterPresenter.s2", fallback: "You're one step away from a complete setup")
    /// Your wallet has a basic backup
    internal static let s3 = L10n.tr("Localizable", "SecurityCenterPresenter.s3", fallback: "Your wallet has a basic backup")
  }
  internal enum SecurityCenterViewController {
    /// Presentation/Screen/SecurityCenter/SecurityCenterViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SecurityCenterViewController.s1", fallback: "Security Center")
    /// You completed your setup
    internal static let s2 = L10n.tr("Localizable", "SecurityCenterViewController.s2", fallback: "You completed your setup")
    /// Create another Emergency Kit
    internal static let s3 = L10n.tr("Localizable", "SecurityCenterViewController.s3", fallback: "Create another Emergency Kit")
    /// Export private keys again
    internal static let s4 = L10n.tr("Localizable", "SecurityCenterViewController.s4", fallback: "Export private keys again")
  }
  internal enum SelectFeeViewController {
    /// Presentation/Screen/NewOperation/ChildViews/EditFee/SelectFee/SelectFeeViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SelectFeeViewController.s1", fallback: "Edit network fee")
    /// CONFIRM FEE
    internal static let s2 = L10n.tr("Localizable", "SelectFeeViewController.s2", fallback: "CONFIRM FEE")
    /// Notice:
    internal static let s3 = L10n.tr("Localizable", "SelectFeeViewController.s3", fallback: "Notice:")
    /// Select a confirmation time. What's this?
    internal static let s4 = L10n.tr("Localizable", "SelectFeeViewController.s4", fallback: "Select a confirmation time. What's this?")
    /// Notice: Because you are using all your funds, the fee is deducted from the total amount you are sending.
    internal static let s5 = L10n.tr("Localizable", "SelectFeeViewController.s5", fallback: "Notice: Because you are using all your funds, the fee is deducted from the total amount you are sending.")
  }
  internal enum SessionExpiredViewController {
    /// Presentation/Screen/SessionExpired/SessionExpiredViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SessionExpiredViewController.s1", fallback: "You were logged out")
    /// Your session has expired. Please restart Muun to recover your wallet.
    internal static let s2 = L10n.tr("Localizable", "SessionExpiredViewController.s2", fallback: "Your session has expired. Please restart Muun to recover your wallet.")
    /// RESTART
    internal static let s3 = L10n.tr("Localizable", "SessionExpiredViewController.s3", fallback: "RESTART")
  }
  internal enum SetUpRecoveryCodeWording {
    /// Presentation/Screen/SecurityCenter/SetupRecoveryCode/SetUpRecoveryCodeWording.swift
    internal static let s1 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s1", fallback: "Create an alternative backup")
    /// Write down a code on paper to recover your wallet if you change your phone or reinstall Muun.
    internal static let s10 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s10", fallback: "Write down a code on paper to recover your wallet if you change your phone or reinstall Muun.")
    /// Write down a code on paper to recover your wallet if you forget your password.
    internal static let s11 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s11", fallback: "Write down a code on paper to recover your wallet if you forget your password.")
    /// Improve your security
    internal static let s13 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s13", fallback: "Improve your security")
    /// I understand I will need my Recovery Code if I forget my password.
    internal static let s14 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s14", fallback: "I understand I will need my Recovery Code if I forget my password.")
    /// I understand I will need my Recovery Code to recover my wallet.
    internal static let s15 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s15", fallback: "I understand I will need my Recovery Code to recover my wallet.")
    /// I understand Muun doesn't keep a copy of my Recovery Code, and it can't be changed.
    internal static let s16 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s16", fallback: "I understand Muun doesn't keep a copy of my Recovery Code, and it can't be changed.")
    /// Success!
    internal static let s17 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s17", fallback: "Success!")
    /// You backed up your wallet, and can now recover it using your Recovery Code.
    internal static let s18 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s18", fallback: "You backed up your wallet, and can now recover it using your Recovery Code.")
    /// You can now recover your wallet using your email and Recovery Code.
    internal static let s19 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s19", fallback: "You can now recover your wallet using your email and Recovery Code.")
    /// Write down a code on paper to recover your wallet.
    internal static let s2 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s2", fallback: "Write down a code on paper to recover your wallet.")
    /// Write down a code on paper for additional security.
    internal static let s3 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s3", fallback: "Write down a code on paper for additional security.")
    /// Write down a code on paper in case you forget your password.
    internal static let s4 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s4", fallback: "Write down a code on paper in case you forget your password.")
    /// You created an alternative backup
    internal static let s5 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s5", fallback: "You created an alternative backup")
    /// You can use the code you wrote down to recover your wallet.
    internal static let s6 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s6", fallback: "You can use the code you wrote down to recover your wallet.")
    /// Use your email and the code you wrote down to recover your wallet.
    internal static let s7 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s7", fallback: "Use your email and the code you wrote down to recover your wallet.")
    /// Back up your wallet
    internal static let s8 = L10n.tr("Localizable", "SetUpRecoveryCodeWording.s8", fallback: "Back up your wallet")
  }
  internal enum Settings {
    /// Presentation/Screen/Settings/Settings+Feedback.swift
    internal static let s1 = L10n.tr("Localizable", "Settings.s1", fallback: "You deleted your wallet")
    /// FINISH
    internal static let s2 = L10n.tr("Localizable", "Settings.s2", fallback: "FINISH")
    /// You succesfully changed your password
    internal static let s3 = L10n.tr("Localizable", "Settings.s3", fallback: "You succesfully changed your password")
    /// support team
    internal static let s4 = L10n.tr("Localizable", "Settings.s4", fallback: "support team")
    /// We are sorry to see you go. We would love to know what we could have done better. Reach out to our support team and let us know!
    internal static let s5 = L10n.tr("Localizable", "Settings.s5", fallback: "We are sorry to see you go. We would love to know what we could have done better. Reach out to our support team and let us know!")
  }
  internal enum SettingsViewController {
    /// ADVANCED SETTINGS
    internal static let advanced = L10n.tr("Localizable", "SettingsViewController.advanced", fallback: "ADVANCED SETTINGS")
    /// Cancel
    internal static let cancel = L10n.tr("Localizable", "SettingsViewController.cancel", fallback: "Cancel")
    /// Lightning Network
    internal static let lightningNetwork = L10n.tr("Localizable", "SettingsViewController.lightningNetwork", fallback: "Lightning Network")
    /// OK
    internal static let ok = L10n.tr("Localizable", "SettingsViewController.ok", fallback: "OK")
    /// Bitcoin Network
    internal static let onchain = L10n.tr("Localizable", "SettingsViewController.onchain", fallback: "Bitcoin Network")
    /// Presentation/Screen/Settings/SettingsViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SettingsViewController.s1", fallback: "Settings")
    /// You can’t delete your wallet at this moment
    internal static let s10 = L10n.tr("Localizable", "SettingsViewController.s10", fallback: "You can’t delete your wallet at this moment")
    /// You can't log out at this moment
    internal static let s12 = L10n.tr("Localizable", "SettingsViewController.s12", fallback: "You can't log out at this moment")
    /// Some your payments have pending confirmations. Before logging out, wait for them to confirm.
    internal static let s13 = L10n.tr("Localizable", "SettingsViewController.s13", fallback: "Some your payments have pending confirmations. Before logging out, wait for them to confirm.")
    /// Are you sure you want to log out?
    internal static let s15 = L10n.tr("Localizable", "SettingsViewController.s15", fallback: "Are you sure you want to log out?")
    /// You will need your password or Recovery Code to regain access.
    internal static let s16 = L10n.tr("Localizable", "SettingsViewController.s16", fallback: "You will need your password or Recovery Code to regain access.")
    /// Are you sure?
    internal static let s19 = L10n.tr("Localizable", "SettingsViewController.s19", fallback: "Are you sure?")
    /// GENERAL
    internal static let s2 = L10n.tr("Localizable", "SettingsViewController.s2", fallback: "GENERAL")
    /// You will lose your transaction history.
    internal static let s20 = L10n.tr("Localizable", "SettingsViewController.s20", fallback: "You will lose your transaction history.")
    /// Delete
    internal static let s22 = L10n.tr("Localizable", "SettingsViewController.s22", fallback: "Delete")
    /// You need to empty your wallet. Make a payment using all your funds, and try again when the transaction has 6 confirmations.
    internal static let s23 = L10n.tr("Localizable", "SettingsViewController.s23", fallback: "You need to empty your wallet. Make a payment using all your funds, and try again when the transaction has 6 confirmations.")
    /// Your Feature Flags
    internal static let s24 = L10n.tr("Localizable", "SettingsViewController.s24", fallback: "Your Feature Flags")
    /// Internal Debug Settings
    internal static let s25 = L10n.tr("Localizable", "SettingsViewController.s25", fallback: "Internal Debug Settings")
    /// Use Face ID instead of PIN
    internal static let s26 = L10n.tr("Localizable", "SettingsViewController.s26", fallback: "Use Face ID instead of PIN")
    /// Use Touch ID instead of PIN
    internal static let s27 = L10n.tr("Localizable", "SettingsViewController.s27", fallback: "Use Touch ID instead of PIN")
    /// SECURITY
    internal static let s3 = L10n.tr("Localizable", "SettingsViewController.s3", fallback: "SECURITY")
    /// Log out
    internal static let s4 = L10n.tr("Localizable", "SettingsViewController.s4", fallback: "Log out")
    /// Delete wallet
    internal static let s5 = L10n.tr("Localizable", "SettingsViewController.s5", fallback: "Delete wallet")
    /// Version 
    internal static let s6 = L10n.tr("Localizable", "SettingsViewController.s6", fallback: "Version ")
    /// Bitcoin Unit
    internal static let s7 = L10n.tr("Localizable", "SettingsViewController.s7", fallback: "Bitcoin Unit")
    /// Main Currency
    internal static let s8 = L10n.tr("Localizable", "SettingsViewController.s8", fallback: "Main Currency")
    /// Change password
    internal static let s9 = L10n.tr("Localizable", "SettingsViewController.s9", fallback: "Change password")
    /// Send debug data via email
    internal static let sendDebugData = L10n.tr("Localizable", "SettingsViewController.sendDebugData", fallback: "Send debug data via email")
  }
  internal enum SetupEmailWording {
    /// Presentation/Screen/SecurityCenter/SetupEmail/SetupEmailWording.swift
    internal static let s1 = L10n.tr("Localizable", "SetupEmailWording.s1", fallback: "Back up your wallet")
    /// Improve your security
    internal static let s10 = L10n.tr("Localizable", "SetupEmailWording.s10", fallback: "Improve your security")
    /// Enter a recovery email
    internal static let s11 = L10n.tr("Localizable", "SetupEmailWording.s11", fallback: "Enter a recovery email")
    /// How will Muun use my email?
    internal static let s12 = L10n.tr("Localizable", "SetupEmailWording.s12", fallback: "How will Muun use my email?")
    /// You will receive a verification link. How will Muun use my email?
    internal static let s13 = L10n.tr("Localizable", "SetupEmailWording.s13", fallback: "You will receive a verification link. How will Muun use my email?")
    /// I understand I will need my password and access to my email to recover my wallet.
    internal static let s14 = L10n.tr("Localizable", "SetupEmailWording.s14", fallback: "I understand I will need my password and access to my email to recover my wallet.")
    /// I understand that Muun can't reset my password if I forget it.
    internal static let s15 = L10n.tr("Localizable", "SetupEmailWording.s15", fallback: "I understand that Muun can't reset my password if I forget it.")
    /// Success!
    internal static let s16 = L10n.tr("Localizable", "SetupEmailWording.s16", fallback: "Success!")
    /// You backed up your wallet, and can now recover it using your email and password.
    internal static let s17 = L10n.tr("Localizable", "SetupEmailWording.s17", fallback: "You backed up your wallet, and can now recover it using your email and password.")
    /// Use your email and a password to conveniently recover your wallet if you change your phone or reinstall Muun.
    internal static let s18 = L10n.tr("Localizable", "SetupEmailWording.s18", fallback: "Use your email and a password to conveniently recover your wallet if you change your phone or reinstall Muun.")
    /// Use your email and a password to conveniently recover your wallet if you change your phone or reinstall Muun.
    /// 
    /// This enables multi-factor authentication, improving security when you use your Recovery Code.
    internal static let s19 = L10n.tr("Localizable", "SetupEmailWording.s19", fallback: "Use your email and a password to conveniently recover your wallet if you change your phone or reinstall Muun.\n\nThis enables multi-factor authentication, improving security when you use your Recovery Code.")
    /// Use your email and a password to recover your wallet.
    internal static let s2 = L10n.tr("Localizable", "SetupEmailWording.s2", fallback: "Use your email and a password to recover your wallet.")
    /// Create a recovery method in case you change your phone or reinstall Muun.
    internal static let s3 = L10n.tr("Localizable", "SetupEmailWording.s3", fallback: "Create a recovery method in case you change your phone or reinstall Muun.")
    /// Use your email and a password to recover your wallet.
    internal static let s4 = L10n.tr("Localizable", "SetupEmailWording.s4", fallback: "Use your email and a password to recover your wallet.")
    /// You backed up your wallet
    internal static let s5 = L10n.tr("Localizable", "SetupEmailWording.s5", fallback: "You backed up your wallet")
    /// Use %@ and your password to recover your wallet.
    internal static func s6(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SetupEmailWording.s6", String(describing: p1), fallback: "Use %@ and your password to recover your wallet.")
    }
    /// Back up with password
    internal static let s8 = L10n.tr("Localizable", "SetupEmailWording.s8", fallback: "Back up with password")
  }
  internal enum ShareEmergencyKitView {
    /// Choose your preferred cloud service to ensure your Kit is never lost.
    internal static let description = L10n.tr("Localizable", "ShareEmergencyKitView.description", fallback: "Choose your preferred cloud service to ensure your Kit is never lost.")
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Share/ShareEmergencyKitView.swift
    internal static let exportTitle = L10n.tr("Localizable", "ShareEmergencyKitView.exportTitle", fallback: "Save your Emergency Kit")
    /// I don’t want to use cloud storage
    internal static let saveManually = L10n.tr("Localizable", "ShareEmergencyKitView.saveManually", fallback: "I don’t want to use cloud storage")
    /// Update your Emergency Kit
    internal static let updateTitle = L10n.tr("Localizable", "ShareEmergencyKitView.updateTitle", fallback: "Update your Emergency Kit")
  }
  internal enum ShareEmergencyKitViewController {
    /// Cancel
    internal static let alertCancel = L10n.tr("Localizable", "ShareEmergencyKitViewController.alertCancel", fallback: "Cancel")
    /// Retry
    internal static let alertRetry = L10n.tr("Localizable", "ShareEmergencyKitViewController.alertRetry", fallback: "Retry")
    /// We couldn’t upload your Emergency Kit to the cloud. Please, check your connection and try again.
    internal static let ekUploadErrorDescription = L10n.tr("Localizable", "ShareEmergencyKitViewController.ekUploadErrorDescription", fallback: "We couldn’t upload your Emergency Kit to the cloud. Please, check your connection and try again.")
    /// Your Emergency Kit could not be saved
    internal static let ekUploadErrorTitle = L10n.tr("Localizable", "ShareEmergencyKitViewController.ekUploadErrorTitle", fallback: "Your Emergency Kit could not be saved")
    /// Muun - Emergency Kit.pdf
    internal static let fileName = L10n.tr("Localizable", "ShareEmergencyKitViewController.fileName", fallback: "Muun - Emergency Kit.pdf")
    /// We couldn't generate your Emergency Kit.
    internal static let generateEmergencyKitError = L10n.tr("Localizable", "ShareEmergencyKitViewController.generateEmergencyKitError", fallback: "We couldn't generate your Emergency Kit.")
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Share/ShareEmergencyKitViewController.swift
    internal static let s1 = L10n.tr("Localizable", "ShareEmergencyKitViewController.s1", fallback: "Emergency Kit")
    /// Updating your Emergency Kit
    internal static let updating = L10n.tr("Localizable", "ShareEmergencyKitViewController.updating", fallback: "Updating your Emergency Kit")
    /// Uploading your Emergency Kit
    internal static let uploading = L10n.tr("Localizable", "ShareEmergencyKitViewController.uploading", fallback: "Uploading your Emergency Kit")
  }
  internal enum ShippingFormView {
    /// City
    internal static let city = L10n.tr("Localizable", "ShippingFormView.city", fallback: "City")
    /// City is required
    internal static let cityRequired = L10n.tr("Localizable", "ShippingFormView.cityRequired", fallback: "City is required")
    /// Country / Region
    internal static let countryRegion = L10n.tr("Localizable", "ShippingFormView.countryRegion", fallback: "Country / Region")
    /// Email
    internal static let email = L10n.tr("Localizable", "ShippingFormView.email", fallback: "Email")
    /// Enter a valid email
    internal static let emailInvalid = L10n.tr("Localizable", "ShippingFormView.emailInvalid", fallback: "Enter a valid email")
    /// Email is required
    internal static let emailRequired = L10n.tr("Localizable", "ShippingFormView.emailRequired", fallback: "Email is required")
    /// Full name
    internal static let fullName = L10n.tr("Localizable", "ShippingFormView.fullName", fallback: "Full name")
    /// Full name is required
    internal static let fullNameRequired = L10n.tr("Localizable", "ShippingFormView.fullNameRequired", fallback: "Full name is required")
    /// Shipping address
    internal static let shippingAddress = L10n.tr("Localizable", "ShippingFormView.shippingAddress", fallback: "Shipping address")
    /// Shipping address is required
    internal static let shippingAddressRequired = L10n.tr("Localizable", "ShippingFormView.shippingAddressRequired", fallback: "Shipping address is required")
    /// State
    internal static let state = L10n.tr("Localizable", "ShippingFormView.state", fallback: "State")
    /// State is required
    internal static let stateRequired = L10n.tr("Localizable", "ShippingFormView.stateRequired", fallback: "State is required")
    /// ZIP code
    internal static let zipCode = L10n.tr("Localizable", "ShippingFormView.zipCode", fallback: "ZIP code")
    /// ZIP code is required
    internal static let zipCodeRequired = L10n.tr("Localizable", "ShippingFormView.zipCodeRequired", fallback: "ZIP code is required")
  }
  internal enum ShippingViewController {
    /// GO TO CHECKOUT
    internal static let cta = L10n.tr("Localizable", "ShippingViewController.cta", fallback: "GO TO CHECKOUT")
    /// Information needed to deliver your card.
    internal static let subtitle = L10n.tr("Localizable", "ShippingViewController.subtitle", fallback: "Information needed to deliver your card.")
    /// Shipping
    internal static let title = L10n.tr("Localizable", "ShippingViewController.title", fallback: "Shipping")
  }
  internal enum SignInAuthorizeEmailViewController {
    /// Presentation/Screen/RecoverWallet/VerifyEmail/SignInAuthorizeEmailViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignInAuthorizeEmailViewController.s1", fallback: "Authorize wallet recovery")
    /// Recover your wallet
    internal static let s2 = L10n.tr("Localizable", "SignInAuthorizeEmailViewController.s2", fallback: "Recover your wallet")
    /// Choose Email
    internal static let s3 = L10n.tr("Localizable", "SignInAuthorizeEmailViewController.s3", fallback: "Choose Email")
    /// You will receive an authorization email at %@. Please click the link in the email to continue.
    internal static func s4(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SignInAuthorizeEmailViewController.s4", String(describing: p1), fallback: "You will receive an authorization email at %@. Please click the link in the email to continue.")
    }
  }
  internal enum SignInEmailAndRCViewController {
    /// Presentation/Screen/RecoverWallet/RecoveryCode/SignInEmailAndRCViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s1", fallback: "Recover your wallet")
    /// You haven't completed setting up this Recovery Code. You should have a newer one. Please, find it and try again.
    internal static let s10 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s10", fallback: "You haven't completed setting up this Recovery Code. You should have a newer one. Please, find it and try again.")
    /// Your credentials (email and Recovery Code) don't match.
    internal static let s11 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s11", fallback: "Your credentials (email and Recovery Code) don't match.")
    /// Please make sure you enter the Recovery Code that recovers the wallet using the email %@
    internal static func s12(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SignInEmailAndRCViewController.s12", String(describing: p1), fallback: "Please make sure you enter the Recovery Code that recovers the wallet using the email %@")
    }
    /// Accept
    internal static let s13 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s13", fallback: "Accept")
    /// Enter your Recovery Code
    internal static let s2 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s2", fallback: "Enter your Recovery Code")
    /// You set it up on %@ and most likely wrote it on a paper. What's this?
    internal static func s3(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SignInEmailAndRCViewController.s3", String(describing: p1), fallback: "You set it up on %@ and most likely wrote it on a paper. What's this?")
    }
    /// What's this?
    internal static let s4 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s4", fallback: "What's this?")
    /// You most likely wrote it on a paper. What's this?
    internal static let s5 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s5", fallback: "You most likely wrote it on a paper. What's this?")
    /// Wrong Recovery Code. Please try again.
    internal static let s7 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s7", fallback: "Wrong Recovery Code. Please try again.")
    /// ENTER RECOVERY CODE
    internal static let s8 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s8", fallback: "ENTER RECOVERY CODE")
    /// Invalid Recovery Code
    internal static let s9 = L10n.tr("Localizable", "SignInEmailAndRCViewController.s9", fallback: "Invalid Recovery Code")
  }
  internal enum SignInEmailViewController {
    /// Presentation/Screen/RecoverWallet/Email/SignInEmailViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignInEmailViewController.s1", fallback: "Recover your wallet")
    /// Enter your email
    internal static let s2 = L10n.tr("Localizable", "SignInEmailViewController.s2", fallback: "Enter your email")
    /// You chose it when you set up your wallet.
    internal static let s3 = L10n.tr("Localizable", "SignInEmailViewController.s3", fallback: "You chose it when you set up your wallet.")
    /// Your email
    internal static let s4 = L10n.tr("Localizable", "SignInEmailViewController.s4", fallback: "Your email")
    /// you@example.com
    internal static let s5 = L10n.tr("Localizable", "SignInEmailViewController.s5", fallback: "you@example.com")
    /// ENTER EMAIL
    internal static let s6 = L10n.tr("Localizable", "SignInEmailViewController.s6", fallback: "ENTER EMAIL")
    /// RECOVER WITH RECOVERY CODE
    internal static let s7 = L10n.tr("Localizable", "SignInEmailViewController.s7", fallback: "RECOVER WITH RECOVERY CODE")
    /// This email is not registered
    internal static let s8 = L10n.tr("Localizable", "SignInEmailViewController.s8", fallback: "This email is not registered")
  }
  internal enum SignInPasswordViewController {
    /// Presentation/Screen/RecoverWallet/Password/SignInPasswordViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignInPasswordViewController.s1", fallback: "Recover your wallet")
    /// Continue
    internal static let s10 = L10n.tr("Localizable", "SignInPasswordViewController.s10", fallback: "Continue")
    /// Cancel
    internal static let s11 = L10n.tr("Localizable", "SignInPasswordViewController.s11", fallback: "Cancel")
    /// Wrong password
    internal static let s12 = L10n.tr("Localizable", "SignInPasswordViewController.s12", fallback: "Wrong password")
    /// Enter your password
    internal static let s2 = L10n.tr("Localizable", "SignInPasswordViewController.s2", fallback: "Enter your password")
    /// Password
    internal static let s3 = L10n.tr("Localizable", "SignInPasswordViewController.s3", fallback: "Password")
    /// At least 8 characters long
    internal static let s4 = L10n.tr("Localizable", "SignInPasswordViewController.s4", fallback: "At least 8 characters long")
    /// ENTER PASSWORD
    internal static let s6 = L10n.tr("Localizable", "SignInPasswordViewController.s6", fallback: "ENTER PASSWORD")
    /// I FORGOT MY PASSWORD
    internal static let s7 = L10n.tr("Localizable", "SignInPasswordViewController.s7", fallback: "I FORGOT MY PASSWORD")
    /// Cancel wallet recovery?
    internal static let s8 = L10n.tr("Localizable", "SignInPasswordViewController.s8", fallback: "Cancel wallet recovery?")
    /// You haven't finished recovering your wallet. You can do this later.
    internal static let s9 = L10n.tr("Localizable", "SignInPasswordViewController.s9", fallback: "You haven't finished recovering your wallet. You can do this later.")
  }
  internal enum SignInWithRCVerifyEmailPresenter {
    /// Presentation/Screen/RecoverWithRC/VerifyEmail/SignInWithRCVerifyEmailPresenter.swift
    internal static let s1 = L10n.tr("Localizable", "SignInWithRCVerifyEmailPresenter.s1", fallback: "Something went wrong")
  }
  internal enum SignInWithRCVerifyEmailViewController {
    /// Presentation/Screen/RecoverWithRC/VerifyEmail/SignInWithRCVerifyEmailViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignInWithRCVerifyEmailViewController.s1", fallback: "Authorize wallet recovery")
    /// Recover your wallet
    internal static let s2 = L10n.tr("Localizable", "SignInWithRCVerifyEmailViewController.s2", fallback: "Recover your wallet")
    /// Choose Email
    internal static let s3 = L10n.tr("Localizable", "SignInWithRCVerifyEmailViewController.s3", fallback: "Choose Email")
    /// You will receive an authorization email at %@. Please click the link in the email to continue.
    internal static func s4(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SignInWithRCVerifyEmailViewController.s4", String(describing: p1), fallback: "You will receive an authorization email at %@. Please click the link in the email to continue.")
    }
  }
  internal enum SignInWithRCView {
    /// Presentation/Screen/RecoverWithRC/InputRC/SignInWithRCView.swift
    internal static let s1 = L10n.tr("Localizable", "SignInWithRCView.s1", fallback: "ENTER RECOVERY CODE")
    /// Enter your recovery code
    internal static let s2 = L10n.tr("Localizable", "SignInWithRCView.s2", fallback: "Enter your recovery code")
    /// What's this?
    internal static let s3 = L10n.tr("Localizable", "SignInWithRCView.s3", fallback: "What's this?")
    /// Wrong Recovery Code. Please try again.
    internal static let s4 = L10n.tr("Localizable", "SignInWithRCView.s4", fallback: "Wrong Recovery Code. Please try again.")
    /// entering your email first
    internal static let s5 = L10n.tr("Localizable", "SignInWithRCView.s5", fallback: "entering your email first")
    /// This Recovery Code can't be used without entering your email first.
    internal static let s6 = L10n.tr("Localizable", "SignInWithRCView.s6", fallback: "This Recovery Code can't be used without entering your email first.")
  }
  internal enum SignInWithRCViewController {
    /// Presentation/Screen/RecoverWithRC/InputRC/SignInWithRCViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignInWithRCViewController.s1", fallback: "Recover your wallet")
  }
  internal enum SignUpEmailViewController {
    /// Presentation/Screen/SecurityCenter/SetupEmail/Email/SignUpEmailViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignUpEmailViewController.s1", fallback: "Need help?")
    /// Email
    internal static let s2 = L10n.tr("Localizable", "SignUpEmailViewController.s2", fallback: "Email")
    /// example@you.com
    internal static let s3 = L10n.tr("Localizable", "SignUpEmailViewController.s3", fallback: "example@you.com")
    /// CONFIRM EMAIL
    internal static let s4 = L10n.tr("Localizable", "SignUpEmailViewController.s4", fallback: "CONFIRM EMAIL")
    /// Another wallet is already using this email
    internal static let s5 = L10n.tr("Localizable", "SignUpEmailViewController.s5", fallback: "Another wallet is already using this email")
  }
  internal enum SignUpPasswordViewController {
    /// Presentation/Screen/SecurityCenter/SetupEmail/Password/SignUpPasswordViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignUpPasswordViewController.s1", fallback: "Create your password")
    /// You haven’t finished setting up your recovery method. You can restart this setup later.
    internal static let s10 = L10n.tr("Localizable", "SignUpPasswordViewController.s10", fallback: "You haven’t finished setting up your recovery method. You can restart this setup later.")
    /// Abort recovery setup?
    internal static let s11 = L10n.tr("Localizable", "SignUpPasswordViewController.s11", fallback: "Abort recovery setup?")
    /// Cancel
    internal static let s12 = L10n.tr("Localizable", "SignUpPasswordViewController.s12", fallback: "Cancel")
    /// Abort
    internal static let s13 = L10n.tr("Localizable", "SignUpPasswordViewController.s13", fallback: "Abort")
    /// CONFIRM PASSWORD
    internal static let s14 = L10n.tr("Localizable", "SignUpPasswordViewController.s14", fallback: "CONFIRM PASSWORD")
    /// Choose something memorable. If possible, avoid old passwords you're already using.
    internal static let s2 = L10n.tr("Localizable", "SignUpPasswordViewController.s2", fallback: "Choose something memorable. If possible, avoid old passwords you're already using.")
    /// At least 8 characters
    internal static let s3 = L10n.tr("Localizable", "SignUpPasswordViewController.s3", fallback: "At least 8 characters")
    /// Your password
    internal static let s4 = L10n.tr("Localizable", "SignUpPasswordViewController.s4", fallback: "Your password")
    /// Eg.: correct horse battery staple
    internal static let s5 = L10n.tr("Localizable", "SignUpPasswordViewController.s5", fallback: "Eg.: correct horse battery staple")
    /// Passwords must match
    internal static let s6 = L10n.tr("Localizable", "SignUpPasswordViewController.s6", fallback: "Passwords must match")
    /// Confirm your password
    internal static let s7 = L10n.tr("Localizable", "SignUpPasswordViewController.s7", fallback: "Confirm your password")
    /// CREATE PASSWORD
    internal static let s9 = L10n.tr("Localizable", "SignUpPasswordViewController.s9", fallback: "CREATE PASSWORD")
  }
  internal enum SignUpVerifyEmailViewController {
    /// Presentation/Screen/SecurityCenter/SetupEmail/VerifyEmail/SignUpVerifyEmailViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SignUpVerifyEmailViewController.s1", fallback: "Verify your recovery email")
    /// Choose Email
    internal static let s2 = L10n.tr("Localizable", "SignUpVerifyEmailViewController.s2", fallback: "Choose Email")
    /// You will receive a verification email at %@. Please click the link in the email to continue.
    internal static func s3(_ p1: Any) -> String {
      return L10n.tr("Localizable", "SignUpVerifyEmailViewController.s3", String(describing: p1), fallback: "You will receive a verification email at %@. Please click the link in the email to continue.")
    }
  }
  internal enum SlidesViewController {
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Slides/SlidesViewController.swift
    internal static let swipe = L10n.tr("Localizable", "SlidesViewController.swipe", fallback: "Swipe to continue")
  }
  internal enum SupportViewController {
    /// Presentation/Screen/Home/Help/SupportViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SupportViewController.s1", fallback: "Please include this support code")
    /// If you have any ideas, comments or problems write us at support@muun.com.
    internal static let s10 = L10n.tr("Localizable", "SupportViewController.s10", fallback: "If you have any ideas, comments or problems write us at support@muun.com.")
    /// Your comments
    internal static let s11 = L10n.tr("Localizable", "SupportViewController.s11", fallback: "Your comments")
    /// Problem description
    internal static let s12 = L10n.tr("Localizable", "SupportViewController.s12", fallback: "Problem description")
    /// SEND FEEDBACK
    internal static let s13 = L10n.tr("Localizable", "SupportViewController.s13", fallback: "SEND FEEDBACK")
    /// REPORT PROBLEM
    internal static let s14 = L10n.tr("Localizable", "SupportViewController.s14", fallback: "REPORT PROBLEM")
    /// OPEN EMAIL CLIENT
    internal static let s15 = L10n.tr("Localizable", "SupportViewController.s15", fallback: "OPEN EMAIL CLIENT")
    /// Choose Email
    internal static let s2 = L10n.tr("Localizable", "SupportViewController.s2", fallback: "Choose Email")
    /// Cancel
    internal static let s3 = L10n.tr("Localizable", "SupportViewController.s3", fallback: "Cancel")
    /// Support code copied to clipboard
    internal static let s4 = L10n.tr("Localizable", "SupportViewController.s4", fallback: "Support code copied to clipboard")
    /// Let's make Muun even better together
    internal static let s5 = L10n.tr("Localizable", "SupportViewController.s5", fallback: "Let's make Muun even better together")
    /// Report a problem
    internal static let s6 = L10n.tr("Localizable", "SupportViewController.s6", fallback: "Report a problem")
    /// Help and Feedback
    internal static let s7 = L10n.tr("Localizable", "SupportViewController.s7", fallback: "Help and Feedback")
    /// Share your ideas and comments. Your feedback is important to us.
    internal static let s8 = L10n.tr("Localizable", "SupportViewController.s8", fallback: "Share your ideas and comments. Your feedback is important to us.")
    /// Please describe your problem in detail. We'll come back to you as soon as possible.
    internal static let s9 = L10n.tr("Localizable", "SupportViewController.s9", fallback: "Please describe your problem in detail. We'll come back to you as soon as possible.")
  }
  internal enum SyncViewController {
    /// Presentation/Screen/Sync/SyncViewController.swift
    internal static let s1 = L10n.tr("Localizable", "SyncViewController.s1", fallback: "Loading your wallet")
    /// Creating your wallet
    internal static let s2 = L10n.tr("Localizable", "SyncViewController.s2", fallback: "Creating your wallet")
    /// Warning
    internal static let s3 = L10n.tr("Localizable", "SyncViewController.s3", fallback: "Warning")
    /// You haven't completed the setup for the Recovery Code you just used to recover your wallet.
    /// 
    /// Please visit the Security Center to back up your wallet with a new Recovery Code, and make sure you finish the setup this time.
    /// 
    /// As soon as you create a new Recovery Code, the current one will be invalidated.
    /// 
    internal static let s4 = L10n.tr("Localizable", "SyncViewController.s4", fallback: "You haven't completed the setup for the Recovery Code you just used to recover your wallet.\n\nPlease visit the Security Center to back up your wallet with a new Recovery Code, and make sure you finish the setup this time.\n\nAs soon as you create a new Recovery Code, the current one will be invalidated.\n")
    /// GOT IT!
    internal static let s5 = L10n.tr("Localizable", "SyncViewController.s5", fallback: "GOT IT!")
  }
  internal enum TaprootActivatedPopup {
    /// You can now send and receive payments using Taproot addresses. Your payments will be cheaper and less traceable.
    internal static let description = L10n.tr("Localizable", "TaprootActivatedPopup.description", fallback: "You can now send and receive payments using Taproot addresses. Your payments will be cheaper and less traceable.")
    /// EXCELLENT
    internal static let ok = L10n.tr("Localizable", "TaprootActivatedPopup.ok", fallback: "EXCELLENT")
    /// TaprootActivatedPopup
    internal static let title = L10n.tr("Localizable", "TaprootActivatedPopup.title", fallback: "Taproot is live!")
  }
  internal enum TaprootActivationSlides {
    /// You haven't activated Taproot yet. You can restart this process later.
    internal static let abortDescription = L10n.tr("Localizable", "TaprootActivationSlides.abortDescription", fallback: "You haven't activated Taproot yet. You can restart this process later.")
    /// Leave activation?
    internal static let abortTitle = L10n.tr("Localizable", "TaprootActivationSlides.abortTitle", fallback: "Leave activation?")
    /// Taproot is one of the most anticipated upgrades in bitcoin.
    /// 
    /// Starting with cheaper and less traceable payments, Taproot is setting the stage for massive innovation in bitcoin.
    internal static let description1 = L10n.tr("Localizable", "TaprootActivationSlides.description1", fallback: "Taproot is one of the most anticipated upgrades in bitcoin.\n\nStarting with cheaper and less traceable payments, Taproot is setting the stage for massive innovation in bitcoin.")
    /// Taproot uses new scripts to create the addresses where you'll receive funds.
    /// 
    /// To recover those funds in an emergency, these scripts need to be included in your Emergency Kit.
    internal static let description2 = L10n.tr("Localizable", "TaprootActivationSlides.description2", fallback: "Taproot uses new scripts to create the addresses where you'll receive funds.\n\nTo recover those funds in an emergency, these scripts need to be included in your Emergency Kit.")
    /// Keep total control over your funds by updating your Emergency Kit before ever using Taproot.
    /// 
    /// The updated Kit replaces the one you already have, but your Recovery Code doesn't change.
    internal static let description3 = L10n.tr("Localizable", "TaprootActivationSlides.description3", fallback: "Keep total control over your funds by updating your Emergency Kit before ever using Taproot.\n\nThe updated Kit replaces the one you already have, but your Recovery Code doesn't change.")
    /// UPDATE YOUR KIT
    internal static let finish = L10n.tr("Localizable", "TaprootActivationSlides.finish", fallback: "UPDATE YOUR KIT")
    /// Leave
    internal static let leave = L10n.tr("Localizable", "TaprootActivationSlides.leave", fallback: "Leave")
    /// Stay
    internal static let stay = L10n.tr("Localizable", "TaprootActivationSlides.stay", fallback: "Stay")
    /// A giant leap for bitcoin
    internal static let title1 = L10n.tr("Localizable", "TaprootActivationSlides.title1", fallback: "A giant leap for bitcoin")
    /// Enabled by powerful scripts
    internal static let title2 = L10n.tr("Localizable", "TaprootActivationSlides.title2", fallback: "Enabled by powerful scripts")
    /// Completely secure
    internal static let title3 = L10n.tr("Localizable", "TaprootActivationSlides.title3", fallback: "Completely secure")
  }
  internal enum TargetedFeeTableViewCell {
    /// Presentation/Screen/NewOperation/ChildViews/EditFee/SelectFee/Cell/TargetedFeeTableViewCell.swift
    internal static func s1(_ p1: Any) -> String {
      return L10n.tr("Localizable", "TargetedFeeTableViewCell.s1", String(describing: p1), fallback: "Less than %@")
    }
  }
  internal enum TitleTableViewCell {
    /// Presentation/Screen/NewOperation/ChildViews/EditFee/SelectFee/Cell/TitleTableViewCell.swift
    internal static let s1 = L10n.tr("Localizable", "TitleTableViewCell.s1", fallback: "What's this?")
  }
  internal enum TransactionListEmptyView {
    /// Receive your first payment and get it started!
    internal static let description = L10n.tr("Localizable", "TransactionListEmptyView.description", fallback: "Receive your first payment and get it started!")
    /// Receive
    internal static let descriptionCta = L10n.tr("Localizable", "TransactionListEmptyView.descriptionCta", fallback: "Receive")
    /// Presentation/Screen/TransactionListEmptyView.swift
    internal static let title = L10n.tr("Localizable", "TransactionListEmptyView.title", fallback: "Your payment history will appear here")
  }
  internal enum TransactionListViewController {
    /// Presentation/Screen/TransactionListViewController.swift
    internal static let vcTitle = L10n.tr("Localizable", "TransactionListViewController.vcTitle", fallback: "Transactions")
  }
  internal enum UIBarButtonItem {
    /// Extension/UIBarButtonItem+Extension.swift
    internal static func s1(_ p1: Any, _ p2: Any) -> String {
      return L10n.tr("Localizable", "UIBarButtonItem.s1", String(describing: p1), String(describing: p2), fallback: "%@ of %@")
    }
  }
  internal enum UnifiedAdvancedOptionsView {
    /// Presentation/Component/Receive/Lightning/UnifiedAdvancedOptionsView.swift
    internal static let header = L10n.tr("Localizable", "UnifiedAdvancedOptionsView.header", fallback: "Settings")
  }
  internal enum UpdateAppViewController {
    /// Presentation/Screen/UpdateApp/UpdateAppViewController.swift
    internal static let s1 = L10n.tr("Localizable", "UpdateAppViewController.s1", fallback: "Update Required")
    /// This version is too old. You need to update your Muun app.
    internal static let s2 = L10n.tr("Localizable", "UpdateAppViewController.s2", fallback: "This version is too old. You need to update your Muun app.")
    /// UPDATE APP
    internal static let s3 = L10n.tr("Localizable", "UpdateAppViewController.s3", fallback: "UPDATE APP")
  }
  internal enum VerifyEmergencyKitView {
    /// Presentation/Screen/SecurityCenter/EmergencyKit/Verify/VerifyEmergencyKitView.swift
    internal static let done = L10n.tr("Localizable", "VerifyEmergencyKitView.done", fallback: "DONE")
  }
  internal enum VerifyRecoveryCodeViewController {
    /// Presentation/Screen/SecurityCenter/SetupRecoveryCode/Verify/VerifyRecoveryCodeViewController.swift
    internal static let s1 = L10n.tr("Localizable", "VerifyRecoveryCodeViewController.s1", fallback: "Confirm your Recovery Code")
    /// Wrong Recovery Code. Please try again.
    internal static let s2 = L10n.tr("Localizable", "VerifyRecoveryCodeViewController.s2", fallback: "Wrong Recovery Code. Please try again.")
    /// CONFIRM RECOVERY CODE
    internal static let s3 = L10n.tr("Localizable", "VerifyRecoveryCodeViewController.s3", fallback: "CONFIRM RECOVERY CODE")
  }
  internal enum WaitForEmailView {
    /// Presentation/Screen/Settings/ChangePassword/VerifyEmail/WaitForEmailView.swift
    internal static let s1 = L10n.tr("Localizable", "WaitForEmailView.s1", fallback: "Verifying...")
    /// Open your latest email.
    internal static let s2 = L10n.tr("Localizable", "WaitForEmailView.s2", fallback: "Open your latest email.")
    /// OPEN EMAIL CLIENT
    internal static let s3 = L10n.tr("Localizable", "WaitForEmailView.s3", fallback: "OPEN EMAIL CLIENT")
    /// Open your latest email. The email verification failed because the link you used expired. Click the link in the latest email you received.
    internal static let s4 = L10n.tr("Localizable", "WaitForEmailView.s4", fallback: "Open your latest email. The email verification failed because the link you used expired. Click the link in the latest email you received.")
  }
  internal enum WelcomePopUpView {
    /// LET'S GO
    internal static let button = L10n.tr("Localizable", "WelcomePopUpView.button", fallback: "LET'S GO")
    /// Presentation/Component/PopUp/WelcomePopUpView.swift
    internal static let message = L10n.tr("Localizable", "WelcomePopUpView.message", fallback: "You created a new wallet.\nWelcome to Muun!")
  }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension L10n {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg..., fallback value: String) -> String {
    let format = BundleToken.bundle.localizedString(forKey: key, value: value, table: table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}
// swiftlint:enable convenience_type
