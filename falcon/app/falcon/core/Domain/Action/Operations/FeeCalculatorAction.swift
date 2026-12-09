//
//  FeeCalculatorAction.swift
//  falcon
//
//  Created by Juan Pablo Civile on 21/01/2019.
//  Copyright © 2019 muun. All rights reserved.
//

import Foundation

public struct FeeInfo {
    public let nextTransactionSize: NextTransactionSize
    public let feeWindow: FeeWindow
    public let minFeeRateInSatsPerVByte: Double
    public let exchangeRateWindow: ExchangeRateWindow
}

public class FeeCalculatorAction: AsyncAction<FeeInfo> {

    private let realTimeDataAction: RealTimeDataAction
    private let nextTransactionSizeRepository: NextTransactionSizeRepository
    private let minFeeRateRepository: MinFeeRateRepository
    private let exchangeRateWindowRepository: ExchangeRateWindowRepository

    init(
        realTimeDataAction: RealTimeDataAction,
        nextTransactionSizeRepository: NextTransactionSizeRepository,
        minFeeRateRepository: MinFeeRateRepository,
        exchangeRateWindowRepository: ExchangeRateWindowRepository
    ) {

        self.realTimeDataAction = realTimeDataAction
        self.nextTransactionSizeRepository = nextTransactionSizeRepository
        self.minFeeRateRepository = minFeeRateRepository
        self.exchangeRateWindowRepository = exchangeRateWindowRepository

        super.init(name: "FeeCalculatorAction")
    }

    public func run(isSwap: Bool) {

        let single = realTimeDataAction.getValue()
            .map({ data -> FeeInfo in
                let nts = self.nextTransactionSizeRepository.getNextTransactionSize()!
                let minFeeRate = (self.minFeeRateRepository.fetch().satsPerVByte as NSDecimalNumber)
                    .doubleValue

                // The window libwallet holds, not the one just fetched: if saving it failed,
                // the payment must not show rates libwallet doesn't have.
                guard let exchangeRateWindow = self.exchangeRateWindowRepository
                    .getExchangeRateWindow() else {
                    throw MuunError(Errors.missingExchangeRateWindow)
                }

                return FeeInfo(
                    nextTransactionSize: nts,
                    feeWindow: data.feeWindow,
                    minFeeRateInSatsPerVByte: minFeeRate,
                    exchangeRateWindow: exchangeRateWindow
                )
            })

        runSingle(single)
        // We need to have the latest realTimeData before paying a swap
        realTimeDataAction.run(forceUpdate: isSwap)
    }

    enum Errors: Error {
        case missingExchangeRateWindow
    }
}

extension FeeCalculatorAction.Errors: ClassifiedError {
    var classification: ErrorClassification {
        switch self {
        case .missingExchangeRateWindow:
            return .unexpected
        }
    }
}
