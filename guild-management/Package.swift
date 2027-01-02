// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "GuildManagement",
    platforms: [.macOS("26.6")],
    products: [
        .executable(name: "guild-management", targets: ["GuildManagement"]),
    ],
    dependencies: [
        .package(url: "https://github.com/SilicordHQ/silicord.git", exact: "0.5.0"),
    ],
    targets: [
        .executableTarget(
            name: "GuildManagement",
            dependencies: [.product(name: "Silicord", package: "silicord")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
