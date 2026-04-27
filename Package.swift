// swift-tools-version: 6.3
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "swift-budoux",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(
            name: "BudouX",
            targets: ["BudouX"]
        ),
        .library(
            name: "BudouXFoundation",
            targets: ["BudouXFoundation"]
        )
    ],
    targets: [
        .target(
            name: "BudouX",
            resources: [
                .process("Resources"),
            ]
        ),
        .target(
            name: "BudouXFoundation",
            dependencies: ["BudouX"]
        ),
        .testTarget(
            name: "BudouXTests",
            dependencies: ["BudouX", "BudouXFoundation"]
        ),
    ]
)
