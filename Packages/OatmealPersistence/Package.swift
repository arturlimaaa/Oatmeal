// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "OatmealPersistence",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "OatmealPersistence",
            targets: ["OatmealPersistence"]
        )
    ],
    dependencies: [
        .package(path: "../OatmealCore"),
        .package(url: "https://github.com/groue/GRDB.swift.git", from: "7.0.0")
    ],
    targets: [
        .target(
            name: "OatmealPersistence",
            dependencies: [
                "OatmealCore",
                .product(name: "GRDB", package: "GRDB.swift")
            ]
        ),
        .testTarget(
            name: "OatmealPersistenceTests",
            dependencies: ["OatmealPersistence"]
        )
    ]
)
