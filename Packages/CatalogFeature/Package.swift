// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "CatalogFeature",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "CatalogFeature", targets: ["CatalogFeature"]),
    ],
    targets: [
        .target(name: "CatalogFeature"),
        .testTarget(name: "CatalogFeatureTests", dependencies: ["CatalogFeature"], path: "Tests/CatalogFeatureTests"),
    ]
)
