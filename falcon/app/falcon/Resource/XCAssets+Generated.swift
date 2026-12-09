// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

#if os(macOS)
  import AppKit
#elseif os(iOS)
  import UIKit
#elseif os(tvOS) || os(watchOS)
  import UIKit
#endif
#if canImport(SwiftUI)
  import SwiftUI
#endif

// Deprecated typealiases
@available(*, deprecated, renamed: "ColorAsset.Color", message: "This typealias will be removed in SwiftGen 7.0")
internal typealias AssetColorTypeAlias = ColorAsset.Color
@available(*, deprecated, renamed: "ImageAsset.Image", message: "This typealias will be removed in SwiftGen 7.0")
internal typealias AssetImageTypeAlias = ImageAsset.Image

// swiftlint:disable superfluous_disable_command file_length implicit_return

// MARK: - Asset Catalogs

// swiftlint:disable identifier_name line_length nesting type_body_length type_name
internal enum Asset {
  internal enum Assets {
    internal static let actionCardBackUp = ImageAsset(name: "action_card_back_up")
    internal static let actionCardReceive = ImageAsset(name: "action_card_receive")
    internal static let btcLogo = ImageAsset(name: "btc_logo")
    internal static let camera = ImageAsset(name: "camera")
    internal static let cameraPriming = ImageAsset(name: "camera_priming")
    internal static let changePassword = ImageAsset(name: "change_password")
    internal static let check = ImageAsset(name: "check")
    internal static let chevron = ImageAsset(name: "chevron")
    internal static let chevronAlt = ImageAsset(name: "chevron_alt")
    internal static let clock = ImageAsset(name: "clock")
    internal static let clock0 = ImageAsset(name: "clock_0")
    internal static let clock1 = ImageAsset(name: "clock_1")
    internal static let clock2 = ImageAsset(name: "clock_2")
    internal static let clock3 = ImageAsset(name: "clock_3")
    internal static let clock4 = ImageAsset(name: "clock_4")
    internal static let clock5 = ImageAsset(name: "clock_5")
    internal static let clock6 = ImageAsset(name: "clock_6")
    internal static let clock7 = ImageAsset(name: "clock_7")
    internal static let clock8 = ImageAsset(name: "clock_8")
    internal static let clock9 = ImageAsset(name: "clock_9")
    internal static let clockCoinkite = ImageAsset(name: "clock_coinkite")
    internal static let clockTaproot = ImageAsset(name: "clock_taproot")
    internal static let connectingWithProvider = ImageAsset(name: "connecting_with_provider")
    internal static let copy = ImageAsset(name: "copy")
    internal static let defaultFlag = ImageAsset(name: "default_flag")
    internal static let editPencil = ImageAsset(name: "edit_pencil")
    internal static let editPencilAlt = ImageAsset(name: "edit_pencil_alt")
    internal static let ekActivationCode = ImageAsset(name: "ek_activation_code")
    internal static let ekOptionAnotherCloud = ImageAsset(name: "ek_option_another_cloud")
    internal static let ekOptionDrive = ImageAsset(name: "ek_option_drive")
    internal static let ekOptionIcloud = ImageAsset(name: "ek_option_icloud")
    internal static let ekVerifyDrive = ImageAsset(name: "ek_verify_drive")
    internal static let ekVerifyIcloud = ImageAsset(name: "ek_verify_icloud")
    internal static let emailExpired = ImageAsset(name: "email_expired")
    internal static let emergencyKit1 = ImageAsset(name: "emergency_kit_1")
    internal static let emergencyKit2 = ImageAsset(name: "emergency_kit_2")
    internal static let emergencyKit3 = ImageAsset(name: "emergency_kit_3")
    internal static let emptyTransactions = ImageAsset(name: "empty_transactions")
    internal static let envelope = ImageAsset(name: "envelope")
    internal static let envelopeWithLock = ImageAsset(name: "envelope_with_lock")
    internal static let erase = ImageAsset(name: "erase")
    internal static let feedback = ImageAsset(name: "feedback")
    internal static let help = ImageAsset(name: "help")
    internal static let info = ImageAsset(name: "info")
    internal static let informationIcon = ImageAsset(name: "information_icon")
    internal static let levelUp = ImageAsset(name: "level_up")
    internal static let mLogo = ImageAsset(name: "m_logo")
    internal static let navBack = ImageAsset(name: "nav_back")
    internal static let navClose = ImageAsset(name: "nav_close")
    internal static let notice = ImageAsset(name: "notice")
    internal static let notificationsPriming = ImageAsset(name: "notifications_priming")
    internal static let openArrow = ImageAsset(name: "open_arrow")
    internal static let passwordHide = ImageAsset(name: "password_hide")
    internal static let passwordShow = ImageAsset(name: "password_show")
    internal static let pendingClock = ImageAsset(name: "pending_clock")
    internal static let qrLnurl = ImageAsset(name: "qr_lnurl")
    internal static let radioOption = ImageAsset(name: "radio_option")
    internal static let radioOptionSelected = ImageAsset(name: "radio_option_selected")
    internal static let rbfNotice = ImageAsset(name: "rbf_notice")
    internal static let recoveryCodeMissing = ImageAsset(name: "recovery_code_missing")
    internal static let scConstellationsGemini = ImageAsset(name: "sc_constellations_gemini")
    internal static let scConstellationsSagitarius = ImageAsset(name: "sc_constellations_sagitarius")
    internal static let scConstellationsScorpius = ImageAsset(name: "sc_constellations_scorpius")
    internal static let scConstellationsVirgo = ImageAsset(name: "sc_constellations_virgo")
    internal static let scNumbers1 = ImageAsset(name: "sc_numbers_1")
    internal static let scNumbers2 = ImageAsset(name: "sc_numbers_2")
    internal static let scNumbers3 = ImageAsset(name: "sc_numbers_3")
    internal static let scNumbers4 = ImageAsset(name: "sc_numbers_4")
    internal static let scNumbers5 = ImageAsset(name: "sc_numbers_5")
    internal static let scNumbers6 = ImageAsset(name: "sc_numbers_6")
    internal static let scNumbers7 = ImageAsset(name: "sc_numbers_7")
    internal static let scNumbers8 = ImageAsset(name: "sc_numbers_8")
    internal static let scNumbers9 = ImageAsset(name: "sc_numbers_9")
    internal static let scPlanetsEarth = ImageAsset(name: "sc_planets_earth")
    internal static let scPlanetsMars = ImageAsset(name: "sc_planets_mars")
    internal static let scan = ImageAsset(name: "scan")
    internal static let securityCenter = ImageAsset(name: "security_center")
    internal static let settings = ImageAsset(name: "settings")
    internal static let share = ImageAsset(name: "share")
    internal static let shield = ImageAsset(name: "shield")
    internal static let shortcutReceive = ImageAsset(name: "shortcut_receive")
    internal static let shortcutSend = ImageAsset(name: "shortcut_send")
    internal static let stateError = ImageAsset(name: "state_error")
    internal static let success = ImageAsset(name: "success")
    internal static let taprootActivated = ImageAsset(name: "taproot_activated")
    internal static let taprootCountdown = ImageAsset(name: "taproot_countdown")
    internal static let taprootPreactivated = ImageAsset(name: "taproot_preactivated")
    internal static let taprootSlides1 = ImageAsset(name: "taproot_slides_1")
    internal static let taprootSlides2 = ImageAsset(name: "taproot_slides_2")
    internal static let taprootSlides3 = ImageAsset(name: "taproot_slides_3")
    internal static let tick = ImageAsset(name: "tick")
    internal static let toggleBalance = ImageAsset(name: "toggle_balance")
    internal static let warningHigh = ImageAsset(name: "warning_high")
    internal static let warningLow = ImageAsset(name: "warning_low")
    internal static let welcomeAstronaut = ImageAsset(name: "welcome_astronaut")
  }
  internal enum Colors {
    internal enum Primitives {
      internal static let black = ColorAsset(name: "Primitives/black")
      internal static let black50 = ColorAsset(name: "Primitives/black50")
      internal static let blue100 = ColorAsset(name: "Primitives/blue100")
      internal static let blue200 = ColorAsset(name: "Primitives/blue200")
      internal static let blue300 = ColorAsset(name: "Primitives/blue300")
      internal static let blue300Alpha5 = ColorAsset(name: "Primitives/blue300Alpha5")
      internal static let blue300Alpha55 = ColorAsset(name: "Primitives/blue300Alpha55")
      internal static let blue400 = ColorAsset(name: "Primitives/blue400")
      internal static let blue400Alpha5 = ColorAsset(name: "Primitives/blue400Alpha5")
      internal static let blue400Alpha55 = ColorAsset(name: "Primitives/blue400Alpha55")
      internal static let blue500 = ColorAsset(name: "Primitives/blue500")
      internal static let blue600 = ColorAsset(name: "Primitives/blue600")
      internal static let blue700 = ColorAsset(name: "Primitives/blue700")
      internal static let blue730 = ColorAsset(name: "Primitives/blue730")
      internal static let blue800 = ColorAsset(name: "Primitives/blue800")
      internal static let gray100 = ColorAsset(name: "Primitives/gray100")
      internal static let gray200 = ColorAsset(name: "Primitives/gray200")
      internal static let gray300 = ColorAsset(name: "Primitives/gray300")
      internal static let gray400 = ColorAsset(name: "Primitives/gray400")
      internal static let gray500 = ColorAsset(name: "Primitives/gray500")
      internal static let green100 = ColorAsset(name: "Primitives/green100")
      internal static let green200 = ColorAsset(name: "Primitives/green200")
      internal static let green300 = ColorAsset(name: "Primitives/green300")
      internal static let green400 = ColorAsset(name: "Primitives/green400")
      internal static let green500 = ColorAsset(name: "Primitives/green500")
      internal static let green600 = ColorAsset(name: "Primitives/green600")
      internal static let iosDark = ColorAsset(name: "Primitives/iosDark")
      internal static let metal100 = ColorAsset(name: "Primitives/metal100")
      internal static let metal200 = ColorAsset(name: "Primitives/metal200")
      internal static let metal300 = ColorAsset(name: "Primitives/metal300")
      internal static let metal400 = ColorAsset(name: "Primitives/metal400")
      internal static let metal500 = ColorAsset(name: "Primitives/metal500")
      internal static let metal600 = ColorAsset(name: "Primitives/metal600")
      internal static let metal700 = ColorAsset(name: "Primitives/metal700")
      internal static let metal800 = ColorAsset(name: "Primitives/metal800")
      internal static let orange100 = ColorAsset(name: "Primitives/orange100")
      internal static let orange200 = ColorAsset(name: "Primitives/orange200")
      internal static let orange300 = ColorAsset(name: "Primitives/orange300")
      internal static let orange400 = ColorAsset(name: "Primitives/orange400")
      internal static let orange500 = ColorAsset(name: "Primitives/orange500")
      internal static let orange600 = ColorAsset(name: "Primitives/orange600")
      internal static let red100 = ColorAsset(name: "Primitives/red100")
      internal static let red200 = ColorAsset(name: "Primitives/red200")
      internal static let red300 = ColorAsset(name: "Primitives/red300")
      internal static let red400 = ColorAsset(name: "Primitives/red400")
      internal static let red500 = ColorAsset(name: "Primitives/red500")
      internal static let red600 = ColorAsset(name: "Primitives/red600")
      internal static let white = ColorAsset(name: "Primitives/white")
      internal static let yellow100 = ColorAsset(name: "Primitives/yellow100")
      internal static let yellow200 = ColorAsset(name: "Primitives/yellow200")
      internal static let yellow300 = ColorAsset(name: "Primitives/yellow300")
      internal static let yellow400 = ColorAsset(name: "Primitives/yellow400")
      internal static let yellow500 = ColorAsset(name: "Primitives/yellow500")
      internal static let yellow600 = ColorAsset(name: "Primitives/yellow600")
    }
    internal static let background = ColorAsset(name: "background")
    internal static let black = ColorAsset(name: "black")
    internal static let blueDisabled = ColorAsset(name: "blueDisabled")
    internal static let blueLighttest = ColorAsset(name: "blueLighttest")
    internal static let cardViewBorder = ColorAsset(name: "cardViewBorder")
    internal static let cellBackground = ColorAsset(name: "cellBackground")
    internal static let grayDarkest = ColorAsset(name: "grayDarkest")
    internal static let muunAlmostWhite = ColorAsset(name: "muunAlmostWhite")
    internal static let muunBlue = ColorAsset(name: "muunBlue")
    internal static let muunBlueLight = ColorAsset(name: "muunBlueLight")
    internal static let muunBluePale = ColorAsset(name: "muunBluePale")
    internal static let muunButtonLeft = ColorAsset(name: "muunButtonLeft")
    internal static let muunButtonRight = ColorAsset(name: "muunButtonRight")
    internal static let muunDisabled = ColorAsset(name: "muunDisabled")
    internal static let muunGrayDark = ColorAsset(name: "muunGrayDark")
    internal static let muunGrayLight = ColorAsset(name: "muunGrayLight")
    internal static let muunGreen = ColorAsset(name: "muunGreen")
    internal static let muunGreenOpsBadgeBackground = ColorAsset(name: "muunGreenOpsBadgeBackground")
    internal static let muunGreenOpsBadgeText = ColorAsset(name: "muunGreenOpsBadgeText")
    internal static let muunGreenPale = ColorAsset(name: "muunGreenPale")
    internal static let muunHomeBackgroundColor = ColorAsset(name: "muunHomeBackgroundColor")
    internal static let muunOverlay = ColorAsset(name: "muunOverlay")
    internal static let muunRed = ColorAsset(name: "muunRed")
    internal static let muunWarning = ColorAsset(name: "muunWarning")
    internal static let muunWarningRBF = ColorAsset(name: "muunWarningRBF")
    internal static let noticeBackground = ColorAsset(name: "noticeBackground")
    internal static let noticeBorder = ColorAsset(name: "noticeBorder")
    internal static let oddKeyRowBackground = ColorAsset(name: "oddKeyRowBackground")
    internal static let operationOutgoing = ColorAsset(name: "operationOutgoing")
    internal static let separator = ColorAsset(name: "separator")
    internal static let title = ColorAsset(name: "title")
    internal static let toastLeft = ColorAsset(name: "toastLeft")
    internal static let toastRight = ColorAsset(name: "toastRight")
    internal static let white = ColorAsset(name: "white")
  }
}
// swiftlint:enable identifier_name line_length nesting type_body_length type_name

// MARK: - Implementation Details

internal final class ColorAsset {
  internal fileprivate(set) var name: String

  #if os(macOS)
  internal typealias Color = NSColor
  #elseif os(iOS) || os(tvOS) || os(watchOS)
  internal typealias Color = UIColor
  #endif

  @available(iOS 11.0, tvOS 11.0, watchOS 4.0, macOS 10.13, *)
  internal private(set) lazy var color: Color = {
    guard let color = Color(asset: self) else {
      fatalError("Unable to load color asset named \(name).")
    }
    return color
  }()

  #if os(iOS) || os(tvOS)
  @available(iOS 11.0, tvOS 11.0, *)
  internal func color(compatibleWith traitCollection: UITraitCollection) -> Color {
    let bundle = BundleToken.bundle
    guard let color = Color(named: name, in: bundle, compatibleWith: traitCollection) else {
      fatalError("Unable to load color asset named \(name).")
    }
    return color
  }
  #endif

  #if canImport(SwiftUI)
  @available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
  internal private(set) lazy var swiftUIColor: SwiftUI.Color = {
    SwiftUI.Color(asset: self)
  }()
  #endif

  fileprivate init(name: String) {
    self.name = name
  }
}

internal extension ColorAsset.Color {
  @available(iOS 11.0, tvOS 11.0, watchOS 4.0, macOS 10.13, *)
  convenience init?(asset: ColorAsset) {
    let bundle = BundleToken.bundle
    #if os(iOS) || os(tvOS)
    self.init(named: asset.name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    self.init(named: NSColor.Name(asset.name), bundle: bundle)
    #elseif os(watchOS)
    self.init(named: asset.name)
    #endif
  }
}

#if canImport(SwiftUI)
@available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
internal extension SwiftUI.Color {
  init(asset: ColorAsset) {
    let bundle = BundleToken.bundle
    self.init(asset.name, bundle: bundle)
  }
}
#endif

internal struct ImageAsset {
  internal fileprivate(set) var name: String

  #if os(macOS)
  internal typealias Image = NSImage
  #elseif os(iOS) || os(tvOS) || os(watchOS)
  internal typealias Image = UIImage
  #endif

  @available(iOS 8.0, tvOS 9.0, watchOS 2.0, macOS 10.7, *)
  internal var image: Image {
    let bundle = BundleToken.bundle
    #if os(iOS) || os(tvOS)
    let image = Image(named: name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    let name = NSImage.Name(self.name)
    let image = (bundle == .main) ? NSImage(named: name) : bundle.image(forResource: name)
    #elseif os(watchOS)
    let image = Image(named: name)
    #endif
    guard let result = image else {
      fatalError("Unable to load image asset named \(name).")
    }
    return result
  }

  #if os(iOS) || os(tvOS)
  @available(iOS 8.0, tvOS 9.0, *)
  internal func image(compatibleWith traitCollection: UITraitCollection) -> Image {
    let bundle = BundleToken.bundle
    guard let result = Image(named: name, in: bundle, compatibleWith: traitCollection) else {
      fatalError("Unable to load image asset named \(name).")
    }
    return result
  }
  #endif

  #if canImport(SwiftUI)
  @available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
  internal var swiftUIImage: SwiftUI.Image {
    SwiftUI.Image(asset: self)
  }
  #endif
}

internal extension ImageAsset.Image {
  @available(iOS 8.0, tvOS 9.0, watchOS 2.0, *)
  @available(macOS, deprecated,
    message: "This initializer is unsafe on macOS, please use the ImageAsset.image property")
  convenience init?(asset: ImageAsset) {
    #if os(iOS) || os(tvOS)
    let bundle = BundleToken.bundle
    self.init(named: asset.name, in: bundle, compatibleWith: nil)
    #elseif os(macOS)
    self.init(named: NSImage.Name(asset.name))
    #elseif os(watchOS)
    self.init(named: asset.name)
    #endif
  }
}

#if canImport(SwiftUI)
@available(iOS 13.0, tvOS 13.0, watchOS 6.0, macOS 10.15, *)
internal extension SwiftUI.Image {
  init(asset: ImageAsset) {
    let bundle = BundleToken.bundle
    self.init(asset.name, bundle: bundle)
  }

  init(asset: ImageAsset, label: Text) {
    let bundle = BundleToken.bundle
    self.init(asset.name, bundle: bundle, label: label)
  }

  init(decorative asset: ImageAsset) {
    let bundle = BundleToken.bundle
    self.init(decorative: asset.name, bundle: bundle)
  }
}
#endif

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
