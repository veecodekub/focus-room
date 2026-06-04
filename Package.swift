// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "FocusRoom",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "FocusRoom", targets: ["FocusRoom"])
    ],
    targets: [
        .executableTarget(
            name: "FocusRoom",
            path: ".",
            exclude: [
                ".codex",
                ".git",
                "dist",
                "Resources",
                "script",
                "Tools"
            ],
            sources: [
                "App",
                "Models",
                "Services",
                "Stores",
                "Support",
                "Views"
            ]
        )
    ]
)
