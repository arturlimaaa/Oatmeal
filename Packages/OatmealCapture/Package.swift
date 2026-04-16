// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "OatmealCapture",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "OatmealCapture",
            targets: ["OatmealCapture"]
        )
    ],
    dependencies: [
        .package(path: "../OatmealCore")
    ],
    targets: [
        .target(
            name: "OatmealCapture",
            dependencies: ["OatmealCore"]
        ),
        .testTarget(
            name: "OatmealCaptureTests",
            dependencies: ["OatmealCapture"]
        )
    ]
)
