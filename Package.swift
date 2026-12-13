// swift-tools-version: 6.4
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "Swinub",
    platforms: [.iOS(.v16), .macOS(.v15)],
    products: [
        .library(
            name: "Swinub_Core",
            targets: ["Swinub_Core"]
        ),
        .library(
            name: "Swinub_Foundation",
            targets: ["Swinub_Foundation"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-http-types", from: "1.5.1"),
    ],
    targets: [
        .target(
            name: "Swinub_Core",
            dependencies: [
                .product(name: "HTTPTypes", package: "swift-http-types"),
            ]
        ),
        .target(
            name: "Swinub_Foundation",
            dependencies: [
                "Swinub_Core",
                .product(name: "HTTPTypes", package: "swift-http-types"),
                .product(name: "HTTPTypesFoundation", package: "swift-http-types"),
            ],
            resources: [.copy("Resources/PrivacyInfo.xcprivacy")]
        ),
        .testTarget(
            name: "Swinub_CoreTests",
            dependencies: ["Swinub_Core"]
        ),
        .testTarget(
            name: "Swinub_FoundationTests",
            dependencies: ["Swinub_Core", "Swinub_Foundation"]
        ),
    ]
)

#if !os(Linux)
package.products += [
    .library(
        name: "Swinub",
        targets: ["Swinub"]
    ),
    .library(
        name: "Swinub_AuthenticationServices",
        targets: ["Swinub_AuthenticationServices"]
    ),
]
package.dependencies += [
    .package(url: "https://github.com/noppefoxwolf/CoreTransferableBackport", from: "0.0.4"),
]
package.targets += [
    .target(
        name: "Swinub",
        dependencies: ["Swinub_Core", "Swinub_Foundation"]
    ),
    .target(
        name: "Swinub_AuthenticationServices",
        dependencies: ["Swinub_Core", "Swinub_Foundation"]
    ),
    .testTarget(
        name: "Swinub_AuthenticationServicesTests",
        dependencies: ["Swinub_AuthenticationServices"]
    ),
    .testTarget(
        name: "SwinubServerResponseTests",
        dependencies: ["Swinub_Core", "Swinub_Foundation"]
    ),
]
// Transferable-based multipart support is Apple-only.
package.targets.first { $0.name == "Swinub_Foundation" }?.dependencies.append(
    .product(
        name: "CoreTransferableBackport",
        package: "CoreTransferableBackport",
        condition: .when(platforms: [.iOS, .macOS, .visionOS])
    )
)
#endif

let swiftSettings: [SwiftSetting] = [
    .enableExperimentalFeature("ExistentialAny"),
    .enableExperimentalFeature("StrictConcurrency"),
]

package.targets.forEach { target in
    target.swiftSettings = target.swiftSettings ?? []
    target.swiftSettings?.append(contentsOf: swiftSettings)
}
