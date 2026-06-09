// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "AuthFeature",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "AuthFeature", targets: ["AuthFeature"]),
    ],
    targets: [
        .target(name: "AuthFeature"),
        .testTarget(name: "AuthFeatureTests", dependencies: ["AuthFeature"], path: "Tests/AuthFeatureTests"),
    ]
)
