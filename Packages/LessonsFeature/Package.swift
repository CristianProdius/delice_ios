// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "LessonsFeature",
    defaultLocalization: "en",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "LessonsFeature", targets: ["LessonsFeature"]),
    ],
    dependencies: [
        .package(path: "../DesignSystem"),
        .package(path: "../Networking"),
        .package(path: "../AppCore"),
    ],
    targets: [
        .target(name: "LessonsFeature", dependencies: ["DesignSystem", "Networking", "AppCore"]),
        .testTarget(name: "LessonsFeatureTests", dependencies: ["LessonsFeature"]),
    ]
)
