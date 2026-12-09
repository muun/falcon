//
//  DeviceCheckTokenProvider.swift
//
//  Created by Lucas Serruya on 09/02/2023.
//

import Foundation

public class DeviceCheckTokenProvider {
    private let refreshTimeInSeconds: TimeInterval = 60
    private let paranoidRefreshTimeInSeconds: TimeInterval = 10
    private let attemptsLeftToGenerateTokenOnRequestSucceed = 1
    private var attemptsBurnToGenerateTokenOnRequestSucceed = 0
    // Requests, the refresh timer and DCDevice's completion use the tokens from different threads.
    private let tokensLock = NSLock()
    private var rateLimitedToken: String?
    private var cachedDeviceToken: String?
    private let deviceCheckAdapter: DeviceCheckAdapter
    private let timer: MUTimer

    init(deviceCheckAdapter: DeviceCheckAdapter, timer: MUTimer) {
        self.deviceCheckAdapter = deviceCheckAdapter
        self.timer = timer
    }

    /// Provides device check token
    /// - parameter ignoreRateLimit: if *true* Token will be provided rotating value each 60 seconds
    /// unless DCDevice API is not supported by the device.
    /// If *false* after the token is provided you will need to wait 60 seconds to get a new one.
    func provide(ignoreRateLimit: Bool) -> String? {
        guard ignoreRateLimit else {
            return tokensLock.withLock {
                let token = rateLimitedToken
                rateLimitedToken = nil
                return token
            }
        }

        let token = tokensLock.withLock { cachedDeviceToken }
        if deviceCheckAdapter.isSupported() && token == nil {
            Logger.log(error: NSError(
                domain: "device_check_persistent_token_not_found",
                code: 1
            ))
        }

        return token
    }

    public func start() {
        guard deviceCheckAdapter.isSupported() else {
            return
        }
        checkForToken()
    }

    func reactToRequestSucceded() {
        // Check for paranoid mode so I don't have a race condition with first token generation
        // already triggered by didFinishLaunchWithOptions.
        if isInParanoidMode() && hasReachedMaxAttemptsForRequestSucceed() {
            attemptsBurnToGenerateTokenOnRequestSucceed += 1
            checkForToken()
        }
    }

    public func reactToForegroundAppState() {
        // Check for paranoid mode so I don't have a race condition with first token generation
        // already triggered by didFinishLaunchWithOptions.
        if isInParanoidMode() {
            checkForToken()
        }
    }
}

private extension DeviceCheckTokenProvider {
    func autoRefreshTokenNormalMode() {
        guard !isInNormalMode() else {
            return
        }

        startTimer(refreshTime: refreshTimeInSeconds)
    }

    func autoRefreshTokenParanoidMode() {
        guard !isInParanoidMode() else {
            return
        }
        startTimer(refreshTime: paranoidRefreshTimeInSeconds)
    }

    @objc
    func checkForToken() {
        let hasPendingToken = tokensLock.withLock { rateLimitedToken != nil }
        guard !hasPendingToken, deviceCheckAdapter.isSupported() else {
            return
        }

        deviceCheckAdapter.generateToken { token, error in
            guard let cachedTokenBetweenPeriods = token, error == nil else {
                error.map { Logger.log(error: $0) }
                if self.neverSuccededGeneratingAToken() {
                    self.autoRefreshTokenParanoidMode()
                }
                return
            }
            let encodedDeviceToken = cachedTokenBetweenPeriods.base64EncodedString()
            self.tokensLock.withLock {
                self.rateLimitedToken = encodedDeviceToken
                self.cachedDeviceToken = encodedDeviceToken
            }
            self.autoRefreshTokenNormalMode()
        }
    }

    func startTimer(refreshTime: TimeInterval) {
        timer.stop()
        timer.start(
            timeInterval: refreshTime,
            target: self,
            selector: #selector(self.checkForToken),
            repeats: true
        )
    }

    func neverSuccededGeneratingAToken() -> Bool {
        return tokensLock.withLock { cachedDeviceToken == nil }
    }

    func isInParanoidMode() -> Bool {
        timer.timeInterval == paranoidRefreshTimeInSeconds
    }

    func isInNormalMode() -> Bool {
        timer.timeInterval == refreshTimeInSeconds
    }

    private func hasReachedMaxAttemptsForRequestSucceed() -> Bool {
        let burned = attemptsBurnToGenerateTokenOnRequestSucceed
        let remaining = attemptsLeftToGenerateTokenOnRequestSucceed
        return burned < remaining
    }
}
