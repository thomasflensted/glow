// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Glow",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "GlowCore", targets: ["GlowCore"]),
    ],
    targets: [
        .target(name: "GlowCore"),
        .executableTarget(name: "Glow", dependencies: ["GlowCore"]),
        .testTarget(name: "GlowCoreTests", dependencies: ["GlowCore"]),
        .testTarget(name: "GlowTests", dependencies: ["Glow"]),
    ]
)
