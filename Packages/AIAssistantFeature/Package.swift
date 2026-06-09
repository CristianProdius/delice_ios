// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "AIAssistantFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "AIAssistantFeature", targets: ["AIAssistantFeature"]),
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../Networking"),
        .package(path: "../AppCore"),
    ],
    targets: [
        .target(name: "AIAssistantFeature",
                dependencies: ["DesignSystem", "Networking", "AppCore"]),
        .testTarget(name: "AIAssistantFeatureTests", dependencies: ["AIAssistantFeature"]),
    ]
)
