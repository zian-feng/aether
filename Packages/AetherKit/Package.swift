// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "AetherKit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "AetherCore", targets: ["AetherCore"]),
        .library(name: "AetherDesign", targets: ["AetherDesign"]),
    ],
    dependencies: [
        .package(url: "https://github.com/sindresorhus/Defaults", from: "9.0.0"),
    ],
    targets: [
        // Logic with no windows: models, backends, settings, storage. Tested with `swift test`.
        .target(name: "AetherCore", dependencies: ["Defaults"]),
        // Design tokens and small shared SwiftUI components.
        .target(name: "AetherDesign"),
        .testTarget(name: "AetherCoreTests", dependencies: ["AetherCore"]),
    ]
)
