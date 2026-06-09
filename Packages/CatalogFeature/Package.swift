// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "CatalogFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "CatalogFeature", targets: ["CatalogFeature"]),
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../Networking"),
        .package(path: "../AppCore"),
    ],
    targets: [
        .target(name: "CatalogFeature", dependencies: ["DesignSystem", "Networking", "AppCore"]),
        .testTarget(name: "CatalogFeatureTests", dependencies: ["CatalogFeature"]),
    ]
)
