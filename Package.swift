// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BetterWindowsCore",
    platforms: [.macOS(.v15)],
    targets: [
        .target(name: "BetterWindowsCore", path: "Better Windows/Core"),
        .testTarget(name: "CoreTests", dependencies: ["BetterWindowsCore"], path: "Tests/CoreTests"),
    ]
)
