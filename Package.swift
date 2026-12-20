// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Swinub",
    platforms: [.iOS("18.2"), .macOS("15.2")],
    products: [
        .library(
            name: "SwinubCore",
            targets: ["SwinubCore"]
        ),
        .library(
            name: "_Swinub_Foundation",
            targets: ["_Swinub_Foundation"]
        ),
        .library(
            name: "Swinub",
            targets: ["Swinub"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-http-types", from: "1.8.0"),
    ],
    targets: [
        .target(
            name: "SwinubCore",
            dependencies: [
                .product(name: "HTTPTypes", package: "swift-http-types"),
            ]
        ),
        .target(
            name: "Swinub",
            dependencies: ["SwinubCore", "_Swinub_Foundation"]
        ),
        .target(
            name: "_Swinub_Foundation",
            dependencies: [
                "SwinubCore",
                .product(name: "HTTPTypes", package: "swift-http-types"),
                .product(name: "HTTPTypesFoundation", package: "swift-http-types"),
            ],
            resources: [.copy("Resources/PrivacyInfo.xcprivacy")]
        ),
        .testTarget(
            name: "SwinubCoreTests",
            dependencies: ["SwinubCore"]
        ),
        .testTarget(
            name: "_Swinub_FoundationTests",
            // Depending on the umbrella target keeps it building on Linux,
            // where no other target imports it.
            dependencies: ["Swinub", "SwinubCore", "_Swinub_Foundation"]
        ),
    ]
)

#if !os(Linux)
package.products += [
    .library(
        name: "_Swinub_AuthenticationServices",
        targets: ["_Swinub_AuthenticationServices"]
    ),
    .library(
        name: "_Swinub_CoreTransferable",
        targets: ["_Swinub_CoreTransferable"]
    ),
]
package.targets += [
    .target(
        name: "_Swinub_AuthenticationServices",
        dependencies: ["SwinubCore"]
    ),
    .testTarget(
        name: "_Swinub_AuthenticationServicesTests",
        dependencies: ["SwinubCore", "_Swinub_AuthenticationServices"]
    ),
    .target(
        name: "_Swinub_CoreTransferable",
        dependencies: ["SwinubCore"]
    ),
    .testTarget(
        name: "_Swinub_CoreTransferableTests",
        dependencies: ["SwinubCore", "_Swinub_CoreTransferable"]
    ),
]
#endif

let swiftSettings: [SwiftSetting] = [
    .enableExperimentalFeature("ExistentialAny"),
    .enableExperimentalFeature("StrictConcurrency"),
]

package.targets.forEach { target in
    target.swiftSettings = target.swiftSettings ?? []
    target.swiftSettings?.append(contentsOf: swiftSettings)
}
