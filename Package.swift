// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "CacheSense",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "cachesense", targets: ["CacheSense"]),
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
