// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Glow",
    platforms: [.macOS(.v26)],
    targets: [
        .target(name: "GlowCore"),
        .executableTarget(name: "Glow", dependencies: ["GlowCore"]),
        .testTarget(name: "GlowCoreTests", dependencies: ["GlowCore"]),
    ]
)
