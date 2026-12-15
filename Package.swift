// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Glow",
    platforms: [.macOS(.v26), .iOS(.v26)],
    products: [
        .library(name: "GlowCore", targets: ["GlowCore"]),
        .library(name: "GlowUI", targets: ["GlowUI"]),
    ],
    targets: [
        .target(name: "GlowCore"),
        .target(name: "GlowUI", dependencies: ["GlowCore"]),
        .executableTarget(name: "Glow", dependencies: ["GlowCore", "GlowUI"]),
        .testTarget(name: "GlowCoreTests", dependencies: ["GlowCore"]),
        .testTarget(name: "GlowTests", dependencies: ["Glow"]),
        .testTarget(name: "GlowUITests", dependencies: ["GlowUI"]),
    ]
)
