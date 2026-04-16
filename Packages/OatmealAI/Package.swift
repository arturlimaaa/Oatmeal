// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "OatmealAI",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "OatmealAI",
            targets: ["OatmealAI"]
        )
    ],
    dependencies: [
        .package(path: "../OatmealCore")
    ],
    targets: [
        .target(
            name: "OatmealAI",
            dependencies: ["OatmealCore"]
        ),
        .testTarget(
            name: "OatmealAITests",
            dependencies: ["OatmealAI"]
        )
    ]
)
