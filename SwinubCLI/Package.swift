// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "SwinubCLI",
    platforms: [.macOS("15.2")],
    products: [
        .executable(
            name: "swinub-cli",
            targets: ["SwinubCLI"]
        )
    ],
    dependencies: [
        .package(name: "Swinub", path: ".."),
        .package(url: "https://github.com/apple/swift-argument-parser", from: "1.5.0"),
        .package(url: "https://github.com/hummingbird-project/hummingbird", from: "2.20.0"),
    ],
    targets: [
        .executableTarget(
            name: "SwinubCLI",
            dependencies: [
                .product(name: "Swinub", package: "Swinub"),
                .product(name: "_Swinub_AuthenticationServices", package: "Swinub"),
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "Hummingbird", package: "hummingbird"),
            ]
        )
    ]
)

let swiftSettings: [SwiftSetting] = [
    .enableExperimentalFeature("ExistentialAny"),
    .enableExperimentalFeature("StrictConcurrency"),
]

package.targets.forEach { target in
    target.swiftSettings = target.swiftSettings ?? []
    target.swiftSettings?.append(contentsOf: swiftSettings)
}
