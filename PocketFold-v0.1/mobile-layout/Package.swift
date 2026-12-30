// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MobileLayout",
    platforms: [.iOS(.v16), .macOS(.v13)],
    products: [.library(name: "MobileLayout", targets: ["MobileLayout"])],
    targets: [
        .target(name: "MobileLayout"),
        .testTarget(name: "MobileLayoutTests", dependencies: ["MobileLayout"])
    ]
)
