// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "AppCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "AppCore", targets: ["AppCore"]),
    ],
    dependencies: [
        .package(path: "../Networking"),
        .package(path: "../DesignSystem"),
    ],
    targets: [
        .target(name: "AppCore", dependencies: ["Networking", "DesignSystem"]),
        .testTarget(name: "AppCoreTests", dependencies: ["AppCore"]),
    ]
)
