//
//  WalletService.swift
//  Muun
//
//  Copyright © 2024 muun. All rights reserved.
//

import GRPC
import NIO
import NIOCore
import NIOHPACK
import RxSwift
import SwiftProtobuf

import Libwallet

public class WalletService {
    private static let gracefulCloseDeadline: TimeAmount = .seconds(3)

    private let group: EventLoopGroup = PlatformSupport.makeEventLoopGroup(loopCount: 1)
    private var client: Rpc_WalletServiceNIOClient?
    private var channel: GRPCChannel?
    private let empty = Google_Protobuf_Empty()

    init() {
        connect()
    }

    /// Connect to the libwallet gRPC server.
    func connect() {
        // Close any existing channel before creating a new one.
        disconnect()

        do {
            let newChannel = try makeChannel()
            self.channel = newChannel
            self.client = Rpc_WalletServiceNIOClient(channel: newChannel)
        } catch {
            Logger.log(error: error)
            self.channel = nil
            self.client = nil
        }
    }

    /// Disconnect from the libwallet gRPC server.
    func disconnect() {
        guard let channel = channel else {
            return
        }
        defer {
            self.channel = nil
            self.client = nil
        }
        let promise = group.next().makePromise(of: Void.self)
        promise.futureResult.whenFailure { error in
            Logger.log(.warn, "Failed to close gRPC channel gracefully: \(error)")
        }
        channel.closeGracefully(
            deadline: .now() + WalletService.gracefulCloseDeadline,
            promise: promise
        )
    }

    private func makeChannel() throws -> GRPCChannel {
        let socketPath = Environment.current.libwalletSocketFile.path
        let target = ConnectionTarget.unixDomainSocket(socketPath)
        return try GRPCChannelPool.with(
            target: target,
            transportSecurity: .plaintext,
            eventLoopGroup: group
        )
    }

    func resetData() throws {
        guard let client = client else {
            throw MuunError(ServiceError.defaultError)
        }

        let call = client.resetData(empty)
        _ = try performSyncRequest(call)
    }

    /// A RunDueBackgroundActions call in flight. Cancelling it fails its response with
    /// `BackgroundActionsRunInterruptedError.cancelled`.
    struct RunDueBackgroundActionsCall {
        let response: EventLoopFuture<Void>
        let cancel: () -> Void
    }

    func runDueBackgroundActions(
        _ executionContext: BackgroundActionsExecutionContext,
        timeoutInSeconds: TimeInterval
    ) -> RunDueBackgroundActionsCall {
        // Each run gets its own channel, closed when the call ends. A run can last minutes, but
        // connect() replaces the shared channel on every foreground and background push, giving
        // in-flight calls only gracefulCloseDeadline to finish. A fresh channel also skips the
        // idle-timeout teardown the shared one can hit after a long suspension.
        let channel: GRPCChannel
        do {
            channel = try makeChannel()
        } catch {
            return RunDueBackgroundActionsCall(
                response: group.next().makeFailedFuture(MuunError(error)),
                cancel: {}
            )
        }

        let client = Rpc_WalletServiceNIOClient(channel: channel)

        let request = Rpc_RunDueBackgroundActionsRequest.with { req in
            req.executionContext = executionContext.toRpc()
        }

        let timeout = TimeAmount.seconds(Int64(timeoutInSeconds))
        let call = client.runDueBackgroundActions(
            request,
            callOptions: CallOptions(timeLimit: .timeout(timeout))
        )

        call.status.whenComplete { _ in
            _ = channel.close()
        }

        // Local failures have no trailers.
        let trailers = call.trailingMetadata.map { Optional($0) }.recover { _ in nil }

        let response = call.status.and(trailers).flatMapThrowing { status, trailers in
            switch status.code {
            case .ok:
                return
            case .cancelled:
                throw MuunError(BackgroundActionsRunInterruptedError.cancelled)
            case .deadlineExceeded:
                throw MuunError(BackgroundActionsRunInterruptedError.timedOut)
            default:
                throw self.mapToMuunError(trailers: trailers, grpcError: status)
            }
        }

        return RunDueBackgroundActionsCall(
            response: response,
            cancel: { call.cancel(promise: nil) }
        )
    }

    /// Signs with the security card the user taps, and emits the firmware version it reported.
    func signMessageWithSecurityCard() -> Single<String> {
        guard let client = client else {
            return Single.error(MuunError(ServiceError.defaultError))
        }

        let call = client.signMessageSecurityCard(empty)

        return performAsyncRequest(call).map { $0.firmwareVersion }
    }

    func generateEmergencyKitPDF(
        data: EmergencyKitData,
        outputPath: String,
        language: String
    ) throws -> Rpc_GenerateEmergencyKitPDFResponse {
        guard let client = client else {
            throw MuunError(ServiceError.defaultError)
        }

        let request = Rpc_GenerateEmergencyKitPDFRequest.with { req in
            req.ekInput = Rpc_EKInputRequest.with { ekInput in
                ekInput.firstEncryptedKey = data.userKey
                ekInput.firstFingerprint = data.userFingerprint
                ekInput.secondEncryptedKey = data.muunKey
                ekInput.secondFingerprint = data.muunFingerprint
                ekInput.rcChecksum = data.rcChecksum
            }
            req.outputPath = outputPath
            req.language = language
        }

        let call = client.generateEmergencyKitPDF(request)
        return try performSyncRequest(call)
    }

    func zipDataDir(outputPath: String) {
        guard let client = client else {
            Logger.fatal("grpc client shouldn't be nil")
        }

        let request = Rpc_ZipDataDirRequest.with { req in
            req.outputPath = outputPath
        }

        let call = client.zipDataDir(request)
        do {
            _ = try performSyncRequest(call)
        } catch {
            Logger.log(.err, "Unexpected error: \(error.localizedDescription)")
        }
    }

    func performSyncRequest<Req, Res>(_ call: UnaryCall<Req, Res>) throws -> Res {
        do {
            let response = try call.response.wait()
            return response
        } catch let grpcError as GRPCStatus {
            let trailers: HPACKHeaders?
            do {
                trailers = try call.trailingMetadata.wait()
            } catch {
                Logger.log(.warn, "Failed to fetch gRPC trailers: \(error)")
                trailers = nil
            }
            throw mapToMuunError(trailers: trailers, grpcError: grpcError)
        } catch {
            Logger.log(.err, "Failed to perform gRPC call: \(error)")
            throw MuunError(error)
        }
    }

    func performAsyncRequest<Req, Res>(_ call: UnaryCall<Req, Res>) -> Single<Res> {
        return Single<Res>.create { single in
            DispatchQueue.global(qos: .userInitiated).async {
                do {
                    single(.success(try self.performSyncRequest(call)))
                } catch {
                    single(.error(error))
                }
            }
            return Disposables.create()
        }
    }

    private func mapToMuunError(trailers: HPACKHeaders?, grpcError: GRPCStatus) -> MuunError {

        guard let trailers else {
            return MuunError(grpcError)
        }

        let libwalletGrpcError = LibwalletGrpcError(trailers: trailers)

        guard let errorDetail = libwalletGrpcError.errorDetail else {
            Logger.log(
                .err,
                """
                gRPC code: \(grpcError.localizedDescription),
                Message: \(grpcError.message ?? "No message")
                """
            )
            return MuunError(grpcError)
        }

        Logger.log(
            .err,
            """
            Libwallet error detail:
            - type: \(errorDetail.type)
            - code: \(errorDetail.code)
            - message: \(errorDetail.message)
            - developerMessage: \(errorDetail.developerMessage)
            """
        )

        if libwalletGrpcError.errorDetail?.type == .houston {
            // errorCode is the only property used in UI flows.
            // The rest of properties of DeveloperError are used for
            // logging purposes only.
            // Logs for requestId and status are already handled by libwallet
            let devError = DeveloperError(
                developerMessage: errorDetail.developerMessage,
                errorCode: Int(errorDetail.code),
                message: errorDetail.message,
                requestId: 0,
                status: 0
            )
            return MuunError(devError)
        } else {
            return MuunError(libwalletGrpcError)
        }
    }
}

// MARK: - Key-value storage

extension WalletService {

    private func save(key: String, value: Rpc_Value) {
        let request = Rpc_SaveRequest.with {
            $0.key = key
            $0.value = value
        }

        guard let client = client else {
            Logger.fatal("grpc client shouldn't be nil")
        }
        let call = client.save(request)
        do {
            _ = try performSyncRequest(call)
        } catch {
            Logger.fatal("Unexpected error: \(error.localizedDescription)")
        }
    }

    private func get(key: String) -> Rpc_Value {
        let request = Rpc_GetRequest.with {
            $0.key = key
        }

        guard let client = client else {
            Logger.fatal("grpc client shouldn't be nil")
        }
        let call = client.get(request)
        do {
            return try performSyncRequest(call).value
        } catch {
            Logger.fatal("Unexpected error: \(error.localizedDescription)")
        }
    }

    func saveBool(key: String, value: Bool?) {
        var rpcValue = Rpc_Value()
        if let boolValue = value {
            rpcValue.kind = .boolValue(boolValue)
        } else {
            rpcValue.kind = .nullValue(Rpc_NullValue.nullValue)
        }
        save(key: key, value: rpcValue)
    }

    func getBool(key: String) -> Bool? {
        let value = get(key: key)
        switch value.kind {
        case .boolValue(let bool):
            return bool
        case .nullValue:
            return nil
        default:
            Logger.fatal("Value for key \(key) is not of type Bool")
        }
    }

    func getBool(key: String, defaultValue: Bool) -> Bool {
        return getBool(key: key) ?? defaultValue
    }

    func saveInt32(key: String, value: Int32?) {
        var rpcValue = Rpc_Value()
        if let intValue = value {
            rpcValue.kind = .intValue(intValue)
        } else {
            rpcValue.kind = .nullValue(Rpc_NullValue.nullValue)
        }
        save(key: key, value: rpcValue)
    }

    func getInt32(key: String) -> Int32? {
        let value = get(key: key)
        switch value.kind {
        case .intValue(let int):
            return int
        case .nullValue:
            return nil
        default:
            Logger.fatal("Value for key \(key) is not of type Int32")
        }
    }

    func getInt32(key: String, defaultValue: Int32) -> Int32 {
        getInt32(key: key) ?? defaultValue
    }

    // Unlike the Bool/Int32 helpers, the String ones propagate errors: their callers
    // store data that must degrade gracefully when libwallet is unreachable.
    func saveString(key: String, value: String?) throws {
        guard let client = client else {
            throw MuunError(ServiceError.defaultError)
        }

        var rpcValue = Rpc_Value()
        if let stringValue = value {
            rpcValue.kind = .stringValue(stringValue)
        } else {
            rpcValue.kind = .nullValue(Rpc_NullValue.nullValue)
        }

        let request = Rpc_SaveRequest.with {
            $0.key = key
            $0.value = rpcValue
        }

        _ = try performSyncRequest(client.save(request))
    }

    func getString(key: String) throws -> String? {
        guard let client = client else {
            throw MuunError(ServiceError.defaultError)
        }

        let request = Rpc_GetRequest.with {
            $0.key = key
        }

        let value = try performSyncRequest(client.get(request)).value
        switch value.kind {
        case .stringValue(let string):
            return string
        case .nullValue:
            return nil
        default:
            Logger.log(.err, "Value for key \(key) is not of type String")
            throw MuunError(ServiceError.defaultError)
        }
    }

    func saveLightningServerPublicKey(_ publicKey: WalletPublicKey) throws {
        guard let client = client else {
            throw MuunError(ServiceError.defaultError)
        }

        let request = Rpc_SaveLightningServerPublicKeyRequest.with {
            $0.publicKey = Rpc_LightningServerPublicKey.with { rpcPublicKey in
                rpcPublicKey.key = publicKey.toBase58()
                rpcPublicKey.path = publicKey.path
            }
        }
        _ = try performSyncRequest(client.saveLightningServerPublicKey(request))
    }

    /// Returns nil until the key has been fetched from Houston.
    func getLightningServerPublicKey() throws -> WalletPublicKey? {
        guard let client = client else {
            throw MuunError(ServiceError.defaultError)
        }

        let response = try performSyncRequest(client.getLightningServerPublicKey(empty))
        guard response.hasPublicKey else {
            return nil
        }
        return WalletPublicKey.fromBase58(response.publicKey.key, on: response.publicKey.path)
    }

    func saveExchangeRateWindow(_ window: ExchangeRateWindow) throws {
        guard let client = client else {
            throw MuunError(ServiceError.defaultError)
        }

        let request = Rpc_SaveExchangeRateWindowRequest.with {
            $0.window = Rpc_ExchangeRateWindow.with { rpcWindow in
                rpcWindow.windowID = Int64(window.id)
                rpcWindow.fetchDateInMillis = Int64(window.fetchDate.timeIntervalSince1970 * 1000)
                rpcWindow.rates = window.rates
            }
        }

        _ = try performSyncRequest(client.saveExchangeRateWindow(request))
    }

    /// Returns nil when no window has been stored yet.
    func getExchangeRateWindow() throws -> ExchangeRateWindow? {
        guard let client = client else {
            throw MuunError(ServiceError.defaultError)
        }

        let response = try performSyncRequest(client.getExchangeRateWindow(empty))
        guard response.hasWindow else {
            return nil
        }
        return response.window.toModel()
    }

    private func getByPrefix(prefix: String) -> Rpc_Struct {
        let request = Rpc_GetByPrefixRequest.with {
            $0.prefix = prefix
        }

        guard let client = client else {
            Logger.fatal("grpc client shouldn't be nil")
        }
        let call = client.getByPrefix(request)
        do {
            return try performSyncRequest(call).items
        } catch {
            Logger.fatal("Unexpected error: \(error.localizedDescription)")
        }
    }

    func getBoolByPrefix(prefix: String) -> [String: Bool] {
        let items = getByPrefix(prefix: prefix)
        var result: [String: Bool] = [:]
        items.fields.forEach {
            switch $0.value.kind {
            case .boolValue(let bool):
                return result[$0.key] = bool
            case .nullValue:
                break
            default:
                Logger.fatal("Value for key \($0.key) is not of type Bool")
            }
        }
        return result
    }
}

// MARK: - Security cards marketplace

extension WalletService {

    func fetchSecurityCardsCountries(
        completion: @escaping (Result<[String], Error>) -> Void
    ) {
        guard let client = client else {
            completion(.failure(MuunError(ServiceError.defaultError)))
            return
        }
        let call = client.fetchSecurityCardsCountries(empty)
        performAsyncRequest(call) { completion($0.map { $0.toModel() }) }
    }

    func fetchSecurityCardsMarketplace(
        countryCode: String,
        completion: @escaping (Result<[MarketplaceSecurityCardProvider], Error>) -> Void
    ) {
        guard let client = client else {
            completion(.failure(MuunError(ServiceError.defaultError)))
            return
        }
        let request = Rpc_SCMMarketplaceRequest.with {
            $0.country = Rpc_SCMCountryInfo.with { $0.code = countryCode }
        }
        let call = client.fetchSecurityCardsMarketplaceByCountry(request)
        performAsyncRequest(call) { result in
            completion(result.flatMap { response in Result { try response.toModel() } })
        }
    }

    func fetchSecurityCardDetail(
        countryCode: String,
        cardUuid: String,
        completion: @escaping (Result<SecurityCardDetail, Error>) -> Void
    ) {
        guard let client = client else {
            completion(.failure(MuunError(ServiceError.defaultError)))
            return
        }
        let request = Rpc_SCMCardDetailRequest.with {
            $0.country = Rpc_SCMCountryInfo.with { $0.code = countryCode }
            $0.securityCardUuid = cardUuid
        }
        let call = client.fetchSecurityCardDetail(request)
        performAsyncRequest(call) { result in
            completion(result.flatMap { response in Result { try response.toModel() } })
        }
    }

    func fetchSecurityCardFullSpecs(
        countryCode: String,
        cardUuid: String,
        completion: @escaping (Result<SecurityCardFullSpecs, Error>) -> Void
    ) {
        guard let client = client else {
            completion(.failure(MuunError(ServiceError.defaultError)))
            return
        }
        let request = Rpc_SCMFullSpecsRequest.with {
            $0.country = Rpc_SCMCountryInfo.with { $0.code = countryCode }
            $0.securityCardUuid = cardUuid
        }
        let call = client.fetchSecurityCardFullSpecs(request)
        performAsyncRequest(call) { result in
            completion(result.flatMap { response in Result { try response.toModel() } })
        }
    }

    func saveSecurityCardsMarketplaceControlPlane(
        _ controlPlane: MarketplaceControlPlane,
        completion: @escaping (Result<Void, Error>) -> Void
    ) {
        guard let client = client else {
            completion(.failure(MuunError(ServiceError.defaultError)))
            return
        }
        let request = Rpc_SCMSaveControlPlaneRequest.with {
            $0.countries = controlPlane.countries
            $0.listings = controlPlane.listings.map { listing in
                Rpc_SCMControlPlaneListing.with {
                    $0.providerUuid = listing.providerUuid
                    $0.countries = listing.countries
                }
            }
            $0.cards = controlPlane.cards
        }
        let call = client.saveSecurityCardsMarketplaceControlPlane(request)
        performAsyncRequest(call) { completion($0.map { _ in () }) }
    }

    /// Completion-based variant used by the security cards marketplace actions.
    /// Runs the call off the main thread and delivers the result back on the main
    /// queue so callers can update the UI directly.
    fileprivate func performAsyncRequest<Req, Res>(
        _ call: UnaryCall<Req, Res>,
        completion: @escaping (Result<Res, Error>) -> Void
    ) {
        DispatchQueue.global(qos: .userInitiated).async {
            let result = Result { try self.performSyncRequest(call) }
            DispatchQueue.main.async { completion(result) }
        }
    }
}

// MARK: - Security card pairing

extension WalletService {

    /// Requests a pairing challenge, which libwallet stores until a tap signs it.
    func pairRequestChallenge() -> Completable {
        guard let client = client else {
            return Completable.error(MuunError(ServiceError.defaultError))
        }

        let call = client.pairRequestChallenge(empty)

        return performAsyncRequest(call).asCompletable()
    }

    /// Signs the stored pairing challenge with the tapped card, requesting a new one first when
    /// none is fresh, and submits the card's response. Emits each step as libwallet reports it.
    func pairSignAndSubmitChallenge() -> Observable<SecurityCardPairProgress> {
        return Observable.create { observer in
            guard let client = self.client else {
                observer.onError(MuunError(ServiceError.defaultError))
                return Disposables.create()
            }

            let call = client.pairSignAndSubmitChallenge(self.empty) { progress in
                switch progress.event {
                case .refreshingChallenge:
                    observer.onNext(.refreshingChallenge)
                case .challengeSigned:
                    observer.onNext(.challengeSigned)
                case .completed(let response):
                    observer.onNext(.completed(
                        isKnownProvider: response.isKnownProvider,
                        isCardAlreadyUsed: response.isCardAlreadyUsed
                    ))
                case nil:
                    Logger.log(.warn, "PairSignAndSubmitChallenge sent an event with no step")
                }
            }

            // Local failures have no trailers.
            let trailers = call.trailingMetadata.map { Optional($0) }.recover { _ in nil }

            call.status.and(trailers).whenComplete { result in
                switch result {
                case .success((let status, let trailers)):
                    if status.code == .ok {
                        observer.onCompleted()
                    } else {
                        observer.onError(self.mapToMuunError(trailers: trailers, grpcError: status))
                    }
                case .failure(let error):
                    observer.onError(MuunError(error))
                }
            }

            return Disposables.create {
                call.cancel(promise: nil)
            }
        }
    }
}

// MARK: - Background Actions

private extension BackgroundActionsExecutionContext {

    func toRpc() -> Rpc_ExecutionContext {
        switch self {
        case .foreground:
            return .iosForeground
        case .backgroundRefresh:
            return .iosBackgroundRefresh
        case .backgroundProcessing:
            return .iosBackgroundProcessing
        }
    }
}
