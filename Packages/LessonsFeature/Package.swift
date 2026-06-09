// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "LessonsFeature",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "LessonsFeature", targets: ["LessonsFeature"]),
    ],
    targets: [
        .target(name: "LessonsFeature"),
        .testTarget(name: "LessonsFeatureTests", dependencies: ["LessonsFeature"], path: "Tests/LessonsFeatureTests"),
    ]
)
