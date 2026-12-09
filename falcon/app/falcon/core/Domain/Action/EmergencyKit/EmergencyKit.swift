//
//  EmergencyKit.swift
//  falcon
//
//  Created by Federico Bond on 04/09/2020.
//  Copyright © 2020 muun. All rights reserved.
//

import Foundation

class EmergencyKit: Resolver {

    let verificationCode: String
    let url: URL
    let version: Int
    static let emergencyKitName = "emergency_kit.pdf"
    private static let walletService: WalletService = resolve()

    static func generate(data: EmergencyKitData) throws -> EmergencyKit {
        let url = getEmergencyKitTempPath()
        let timeTracker: TimeTracker = EmergencyKit.resolve()
        let trace = timeTracker.start(.ekNewPdfGeneration)

        return try trace.toMeasure {
            let result = try walletService.generateEmergencyKitPDF(
                data: data,
                outputPath: url.absoluteString,
                language: NSLocale.current.languageCode ?? "en"
            )
            addRenderProfiling(to: trace, from: result)

            return EmergencyKit(
                url: url,
                verificationCode: result.verificationCode,
                version: Int(result.version)
            )
        }
    }

    /// Forward libwallet's per-stage render profiling as children of the PDF-generation trace, so
    /// prod telemetry can validate the offline profiling against real devices.
    private static func addRenderProfiling(
        to trace: Trace,
        from response: Rpc_GenerateEmergencyKitPDFResponse
    ) {
        let p = response.profiling
        let children: [(EmergencyKitRenderChildTrace, Int64)] = [
            (.loadTranslations, p.loadTranslationsMs),
            (.registerFonts, p.registerFontsMs),
            (.registerImages, p.registerImagesMs),
            (.componentsRendering, p.componentsRenderingMs),
            (.createAndSaveOnDisk, p.createAndSaveOnDiskMs),
            (.totalHeapAllocated, p.totalHeapAllocatedBytes),
            (.totalObjectsAllocated, p.totalObjectsAllocated),
            (.totalInsideGo, p.totalInsideGoMs),
            (.kitSizeBytes, p.kitSizeBytes),
            (.drawIcons, p.drawIconsMs)
        ]
        for (child, value) in children {
            trace.addChild(child.rawValue, value: value)
        }
    }

    private static func getEmergencyKitTempPath() -> URL {
        let temporaryDirectoryURL = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        return temporaryDirectoryURL.appendingPathComponent(emergencyKitName)
    }

    private init(url: URL, verificationCode: String, version: Int) {
        self.url = url
        self.verificationCode = verificationCode
        self.version = version
    }

    func dispose() {
        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            Logger.log(.warn, "Could not remove emergency kit PDF")
        }
    }

    func generated() -> ExportEmergencyKit {
        return ExportEmergencyKit(
            lastExportedAt: Date(),
            verificationCode: verificationCode,
            verified: false,
            version: version,
            method: nil
        )
    }

    func exported(method: ExportEmergencyKit.Method) -> ExportEmergencyKit {
        return ExportEmergencyKit(
            lastExportedAt: Date(),
            verificationCode: verificationCode,
            verified: true,
            version: version,
            method: method
        )
    }
}
