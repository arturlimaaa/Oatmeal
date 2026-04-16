// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "Oatmeal",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "Oatmeal",
            targets: ["Oatmeal"]
        )
    ],
    dependencies: [
        .package(path: "Packages/OatmealCore"),
        .package(path: "Packages/OatmealUI"),
        .package(path: "Packages/OatmealAI"),
        .package(path: "Packages/OatmealPersistence"),
        .package(path: "Packages/OatmealCapture"),
    ],
    targets: [
        .executableTarget(
            name: "Oatmeal",
            dependencies: [
                "OatmealCore",
                "OatmealUI",
                "OatmealAI",
                "OatmealPersistence",
                "OatmealCapture",
            ],
            path: "Sources/Oatmeal"
        )
    ]
)
