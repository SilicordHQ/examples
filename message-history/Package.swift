// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "MessageHistory",
    platforms: [.macOS("26.6")],
    products: [
        .executable(name: "message-history", targets: ["MessageHistory"]),
    ],
    dependencies: [
        .package(url: "https://github.com/SilicordHQ/silicord.git", exact: "0.5.0"),
    ],
    targets: [
        .executableTarget(
            name: "MessageHistory",
            dependencies: [.product(name: "Silicord", package: "silicord")]
        ),
    ],
    swiftLanguageModes: [.v6]
)
