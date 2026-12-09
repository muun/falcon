import Foundation
import Libwallet

class LibwalletLogHelper: NSObject, App_provided_dataAppLogSinkProtocol {

    // The levels of Go's slog package.
    private enum Constants {
        static let slogDebug = -4
        static let slogInfo = 0
        static let slogWarn = 4
    }

    func getMinLogLevel() -> Int {
        // This is passed to go code.
        #if DEBUG
        return Constants.slogDebug
        #else
        // Logger.logExplicit keeps only warnings and errors outside DEBUG builds.
        return Constants.slogWarn
        #endif
    }

    func log(_ level: Int, message: String?, file: String?, line: Int, function: String?) throws {
        Logger.logExplicit(
            level: logLevel(fromGo: level),
            message: message ?? "",
            filename: file ?? "<libwallet>",
            line: UInt(clamping: line),
            funcName: function ?? "<unknown>"
        )
    }

    private func logLevel(fromGo level: Int) -> LogLevel {
        switch level {
        case Constants.slogDebug:
            return LogLevel.debug
        case Constants.slogInfo:
            return LogLevel.info
        case Constants.slogWarn:
            return LogLevel.warn
        default:
            // When in doubt, call it an error.
            return LogLevel.err
        }
    }
}
