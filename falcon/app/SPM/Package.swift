// swift-tools-version:6.1
import PackageDescription

let package = Package(
    name: "FalconDependencies",
    defaultLocalization: "en",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(name: "FalconDependencies", targets: ["Dummy"]),
        // The notification service extension links only what it uses, not the app's dependencies.
        .library(name: "FalconExtensionDependencies", targets: ["ExtensionDummy"])
    ],
    dependencies: [
        // Animations
        .package(url: "https://github.com/airbnb/lottie-spm.git", exact: "4.5.2"),

        // gRPC
        .package(url: "https://github.com/grpc/grpc-swift.git", exact: "1.24.2"),

        // Dependency injection
        .package(url: "https://github.com/AliSoftware/Dip.git", exact: "7.1.1"),

        // Google Drive backup of the emergency kit. AppAuth comes with GoogleSignIn; it is listed
        // because the app imports it directly.
        .package(url: "https://github.com/google/GoogleSignIn-iOS.git", exact: "7.1.0"),
        .package(url: "https://github.com/google/google-api-objectivec-client-for-rest.git", exact: "3.5.1"),
        .package(url: "https://github.com/openid/AppAuth-iOS.git", exact: "1.7.3"),

        // Analytics, crash reporting and push notifications
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", exact: "10.24.0")
    ],
    targets: [
        .target(
            name: "Dummy",
            dependencies: [
                .product(name: "Lottie", package: "lottie-spm"),
                .product(name: "GRPC", package: "grpc-swift"),
                .product(name: "Dip", package: "Dip"),
                .product(name: "GoogleSignIn", package: "GoogleSignIn-iOS"),
                .product(name: "GoogleAPIClientForRESTCore", package: "google-api-objectivec-client-for-rest"),
                .product(name: "GoogleAPIClientForREST_Drive", package: "google-api-objectivec-client-for-rest"),
                .product(name: "AppAuthCore", package: "AppAuth-iOS"),
                .product(name: "FirebaseAnalytics", package: "firebase-ios-sdk"),
                .product(name: "FirebaseCrashlytics", package: "firebase-ios-sdk"),
                .product(name: "FirebaseMessaging", package: "firebase-ios-sdk")
            ],
            path: "Sources"
        ),
        .target(
            name: "ExtensionDummy",
            dependencies: [
                .product(name: "FirebaseAnalytics", package: "firebase-ios-sdk"),
                .product(name: "FirebaseCrashlytics", package: "firebase-ios-sdk")
            ],
            path: "ExtensionSources"
        ),

        // Build tools the Xcode build phases run from SourcePackages/artifacts. Nothing links them.
        .binaryTarget(
            name: "SwiftLintBinary",
            url: "https://github.com/realm/SwiftLint/releases/download/0.50.1/SwiftLintBinary-macos.artifactbundle.zip",
            checksum: "487c57b5a39b80d64a20a2d052312c3f5ff1a4ea28e3cf5556e43c5b9a184c0c"
        ),
        .binaryTarget(
            name: "swiftgen",
            url: "https://github.com/SwiftGen/SwiftGen/releases/download/6.6.2/swiftgen-6.6.2.artifactbundle.zip",
            checksum: "7586363e24edcf18c2da3ef90f379e9559c1453f48ef5e8fbc0b818fbbc3a045"
        )
    ]
)
