// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "OatmealCore",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "OatmealCore",
            targets: ["OatmealCore"]
        )
    ],
    targets: [
        .target(
            name: "OatmealCore"
        ),
        .testTarget(
            name: "OatmealCoreTests",
            dependencies: ["OatmealCore"]
        )
    ]
)
