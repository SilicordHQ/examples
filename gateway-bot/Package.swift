// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "GatewayBot",
    platforms: [.macOS("26.6")],
    products: [
        .executable(name: "gateway-bot", targets: ["GatewayBot"]),
    ],
    dependencies: [
        .package(url: "https://github.com/SilicordHQ/silicord.git", exact: "0.5.0"),
    ],
    targets: [
        .executableTarget(
            name: "GatewayBot",
            dependencies: [.product(name: "Silicord", package: "silicord")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
