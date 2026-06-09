// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ProfileFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ProfileFeature", targets: ["ProfileFeature"]),
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../Networking"),
        .package(path: "../AppCore"),
        .package(path: "../AuthFeature"),
    ],
    targets: [
        .target(name: "ProfileFeature", dependencies: ["DesignSystem", "Networking", "AppCore", "AuthFeature"]),
        .testTarget(name: "ProfileFeatureTests", dependencies: ["ProfileFeature"]),
    ]
)
