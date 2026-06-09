// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "ShopFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ShopFeature", targets: ["ShopFeature"]),
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../Networking"),
        .package(path: "../AppCore"),
    ],
    targets: [
        .target(name: "ShopFeature",
                dependencies: ["DesignSystem", "Networking", "AppCore"]),
        .testTarget(name: "ShopFeatureTests", dependencies: ["ShopFeature"]),
    ]
)
