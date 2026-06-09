// swift-tools-version: 5.10
import PackageDescription

let package = Package(
    name: "AppCore",
    platforms: [.iOS(.v17), .macOS(.v13)],
    products: [
        .library(name: "AppCore", targets: ["AppCore"]),
    ],
    dependencies: [
        .package(path: "../Networking"),
    ],
    targets: [
        .target(name: "AppCore", dependencies: ["Networking"]),
        .testTarget(name: "AppCoreTests", dependencies: ["AppCore"]),
    ]
)
