// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "namaz-reminder",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "NamazCore", targets: ["NamazCore"]),
        .executable(name: "NamazReminderCLI", targets: ["NamazReminderCLI"]),
        .executable(name: "NamazReminderMenuBar", targets: ["NamazReminderMenuBar"])
    ],
    dependencies: [
        .package(url: "https://github.com/batoulapps/adhan-swift.git", from: "1.4.0")
    ],
    targets: [
        .target(
            name: "NamazCore",
            dependencies: [
                .product(name: "Adhan", package: "adhan-swift")
            ],
            exclude: [
                "CONTEXT.md"
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .executableTarget(
            name: "NamazReminderCLI",
            dependencies: ["NamazCore"],
            exclude: [
                "CONTEXT.md"
            ]
        ),
        .executableTarget(
            name: "NamazReminderMenuBar",
            dependencies: ["NamazCore"],
            exclude: [
                "CONTEXT.md"
            ]
        )
    ]
)
