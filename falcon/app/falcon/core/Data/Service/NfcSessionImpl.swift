//
//  NfcSessionImpl.swift
//  Muun
//
//  Created by Daniel Mankowski on 05/03/2025.
//  Copyright © 2025 muun. All rights reserved.
//

import CoreNFC
import RxSwift

protocol NfcTextProvider {
    var startMessage: String { get }
    var multipleTagsFound: String { get }
    var notDetected: String { get }
}

final class NfcSessionImpl: NSObject, NfcSession {

    private var session: NFCTagReaderSession?
    private var connectSubject: PublishSubject<Void>?
    private var textProvider: NfcTextProvider?

    /// Initiates an NFC tag reading session.
    func connect(textProvider: NfcTextProvider) -> Completable {
        // Ensure no previous session is left open
        close()

        let subject = PublishSubject<Void>()
        connectSubject = subject

        session = NFCTagReaderSession(
            pollingOption: .iso14443,
            delegate: self,
            queue: .global(qos: .userInitiated)
        )

        self.textProvider = textProvider
        session?.alertMessage = textProvider.startMessage
        session?.begin()

        return subject.ignoreElements()
    }

    func updateMessage(_ message: String) {
        session?.alertMessage = message
    }

    func transmit(message: Data) -> Single<CardNfcResponse> {
        return Single.create { single in
            if case let .iso7816(tag) = self.session?.connectedTag {
                if let apdu = NFCISO7816APDU(data: message) {
                    tag.sendCommand(apdu: apdu) { (response, sw1, sw2, error) in
                        if let error {
                            Logger.log(.err, "Error trasmiting command to NFC tag")
                            single(.error(MuunError(error, classification: .expected)))
                            return
                        }
                        // Combines sw1 and sw2 in a Integer
                        let statusCode = (Int(sw1) & 0xFF) << 8 | (Int(sw2) & 0xFF)
                        let response = CardNfcResponse(response: response, statusCode: statusCode)
                        single(.success(response))
                    }
                } else {
                    Logger.log(.err, "Error decoding APDU command")
                    single(.error(MuunError(CardNfcError.decodingMessageError)))
                }
            } else {
                single(.error(MuunError(CardNfcError.unsupportedTagConnected)))
            }
            return Disposables.create()
        }
    }

    /// Closes the active NFC session and dismisses the system alert.
    ///
    /// - Behavior:
    ///   - If `withErrorMessage` is `nil`, the session is closed successfully
    ///     and the system displays a success checkmark.
    ///   - If `withErrorMessage` is not `nil`, the session is closed with a failure,
    ///     showing the provided error message and a failure icon.
    func close(withErrorMessage msg: String?) {
        if let msg {
            Logger.log(.err, msg)
            session?.invalidate(errorMessage: msg)
        } else {
            // Invalidate with success
            session?.invalidate()
        }
        session = nil
        connectSubject = nil
    }
}

extension NfcSessionImpl: NFCTagReaderSessionDelegate {
    func tagReaderSessionDidBecomeActive(_ session: NFCTagReaderSession) {
        AnalyticsHelper.logEvent(
            SecurityCardTapEvent(type: .tagReaderAlertShown)
        )
        Logger.log(.debug, "NFC session became active.")
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didInvalidateWithError error: Error) {
        // Ignores expected non-critical errors such as user cancellation or session timeout,
        // and only logs and propagates other errors to observers.
        if let readerError = error as? NFCReaderError {
            switch readerError.code {
            case .readerSessionInvalidationErrorUserCanceled:
                return
            case .readerSessionInvalidationErrorSessionTimeout:
                AnalyticsHelper.logEvent(
                    SecurityCardTapEvent(type: .tagReaderSessionTimeout)
                )
                return
            default:
                break
            }
        }
        Logger.log(.warn, "NFC session invalidated with error: \(error.localizedDescription)")
        connectSubject?.onError(MuunError(error, classification: .expected))
    }

    func tagReaderSession(_ session: NFCTagReaderSession, didDetect tags: [NFCTag]) {
        if tags.count > 1 {
            session.alertMessage = textProvider?.multipleTagsFound ?? ""
            session.restartPolling()
            return
        }

        guard let firstTag = tags.first, case .iso7816 = firstTag else {
            session.invalidate(errorMessage: textProvider?.notDetected ?? "")
            Logger.log(.err, "No NFC ISO7816 tag detected.")
            connectSubject?.onError(MuunError(CardNfcError.unsupportedTagConnected))
            return
        }

        session.connect(to: firstTag) { [weak self] error in
            if let error = error {
                Logger.log(.err, "Error connecting to NFC tag: \(error.localizedDescription)")
                self?.connectSubject?.onError(
                    MuunError(error, classification: .expected)
                )
                return
            }
            Logger.log(.debug, "Successfully connected to NFC tag.")
            self?.connectSubject?.onCompleted()
        }
    }
}
