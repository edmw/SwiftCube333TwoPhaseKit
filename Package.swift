// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import Foundation
import PackageDescription

// Conditionally disable SwiftLint plugin in environments without GitHub access
let useSwiftLint = ProcessInfo.processInfo.environment["USE_SWIFTLINT"] != "0"

let package = Package(
    name: "SwiftCube333TwoPhaseKit",
    platforms: [
        .macOS(.v13), .iOS(.v16), .tvOS(.v16), .watchOS(.v10)
    ],
    products: [
        .library(
            name: "SwiftCube333TwoPhaseKit",
            targets: ["SwiftCube333TwoPhaseKit"],
        ),
    ],
    dependencies: useSwiftLint ? [
        .package(url: "https://github.com/SimplyDanny/SwiftLintPlugins", from: "0.65.1"),
    ] : [],
    targets: [
        .target(
            name: "SwiftCube333TwoPhaseKit",
            plugins: useSwiftLint ? [.plugin(name: "SwiftLintBuildToolPlugin", package: "SwiftLintPlugins")] : [],
        ),
        .executableTarget(
            name: "Benchmark",
            dependencies: ["SwiftCube333TwoPhaseKit"],
        ),
        .executableTarget(
            name: "Example",
            dependencies: ["SwiftCube333TwoPhaseKit"],
        ),
        .testTarget(
            name: "SwiftCube333TwoPhaseKitTests",
            dependencies: ["SwiftCube333TwoPhaseKit"],
        ),
    ]
)
