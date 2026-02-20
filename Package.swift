// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CacheSense",
    platforms: [
        .macOS(.v14)  // macOS 14+ for @Observable
    ],
    products: [
        .executable(name: "cachesense", targets: ["CacheSense"]),
        .executable(name: "CacheSenseApp", targets: ["CacheSenseApp"]),
        .library(name: "CacheSenseCore", targets: ["CacheSenseCore"])
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.3.0"),
    ],
    targets: [
        // CLI executable
        .executableTarget(
            name: "CacheSense",
            dependencies: [
                "CacheSenseCore",
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
            ]
        ),
        // MenuBar App
        .executableTarget(
            name: "CacheSenseApp",
            dependencies: ["CacheSenseCore"]
        ),
        // Core library
        .target(
            name: "CacheSenseCore",
            dependencies: []
        ),
        // Tests
        .testTarget(
            name: "CacheSenseCoreTests",
            dependencies: ["CacheSenseCore"]
        ),
    ]
)
