// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "OatmealUI",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "OatmealUI",
            targets: ["OatmealUI"]
        )
    ],
    targets: [
        .target(
            name: "OatmealUI"
        ),
        .testTarget(
            name: "OatmealUITests",
            dependencies: ["OatmealUI"]
        )
    ]
)
