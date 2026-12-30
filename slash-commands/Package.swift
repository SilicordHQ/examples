// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "SlashCommands",
    platforms: [.macOS("26.6")],
    products: [
        .executable(name: "slash-commands", targets: ["SlashCommands"]),
    ],
    dependencies: [
        .package(url: "https://github.com/SilicordHQ/silicord.git", exact: "0.4.0"),
    ],
    targets: [
        .executableTarget(
            name: "SlashCommands",
            dependencies: [.product(name: "Silicord", package: "silicord")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
