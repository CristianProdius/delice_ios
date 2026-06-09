// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "AuthFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "AuthFeature", targets: ["AuthFeature"]),
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../Networking"),
        .package(path: "../AppCore"),
    ],
    targets: [
        .target(name: "AuthFeature", dependencies: ["DesignSystem", "Networking", "AppCore"]),
        .testTarget(name: "AuthFeatureTests", dependencies: ["AuthFeature"]),
    ]
)
