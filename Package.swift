// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FocusGuard",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "FocusGuard", targets: ["FocusGuard"]),
        .executable(name: "FocusGuardMonitor", targets: ["FocusGuardMonitor"])
    ],
    targets: [
        .executableTarget(name: "FocusGuard", path: "Sources/FocusGuard"),
        .executableTarget(name: "FocusGuardMonitor", path: "Sources/FocusGuardMonitor")
    ]
)
