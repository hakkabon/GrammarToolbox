// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "grammar-toolbox",
    platforms: [.macOS(.v11)],
    products: [
        .executable(name: "gt", targets: ["toolbox"]),
    ],
    dependencies: [
        .package(url: "https://github.com/apple/swift-argument-parser.git", from: "1.6.2"),
        .package(url: "https://github.com/hakkabon/Grammar.git", branch: "main"),
        .package(url: "https://github.com/hakkabon/TerminalColors.git", branch: "main"),
    ],
    targets: [
        .target(
            name: "StandardInput",
            dependencies: []
        ),
        .executableTarget(
            name: "toolbox",
            dependencies: [
                "StandardInput",
                .product(name: "Grammar", package: "Grammar"),
                .product(name: "ArgumentParser", package: "swift-argument-parser"),
                .product(name: "TerminalColors", package: "TerminalColors"),
            ],
        ),
    ]
)
