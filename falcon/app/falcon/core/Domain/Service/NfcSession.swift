//
//  NfcSession.swift
//  Muun
//
//  Created by Daniel Mankowski on 28/02/2025.
//  Copyright © 2025 muun. All rights reserved.
//

import RxSwift

struct CardNfcResponse {
    let response: Data
    let statusCode: Int
}

enum CardNfcError: Error {
    /// An error occurred while decoding the message received from Libwallet.
    case decodingMessageError
    /// No NFC tag of type ISO7816 is currently connected.
    case unsupportedTagConnected
}

extension CardNfcError: ClassifiedError {
    var classification: ErrorClassification {
        switch self {
        case .unsupportedTagConnected:
            return .expected
        case .decodingMessageError:
            return .unexpected
        }
    }
}

protocol NfcSession {
    /// Unlike Apollo where a new NfcSession is created per use case, this is a singleton
    /// registered in DataDependencyContainer. Therefore, the textProvider must be passed
    /// in connect() since different use cases could require different texts.
    func connect(textProvider: NfcTextProvider) -> Completable
    /// Replaces the text of the open NFC sheet, to tell the user what is happening mid-tap.
    func updateMessage(_ message: String)
    func transmit(message: Data) -> Single<CardNfcResponse>
    func close(withErrorMessage msg: String?)
}

extension NfcSession {
    func close() {
        close(withErrorMessage: nil)
    }
}
