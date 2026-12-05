// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FocusGuard",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "FocusGuard", targets: ["FocusGuard"])],
    targets: [
        .executableTarget(name: "FocusGuard", path: "Sources/FocusGuard")
    ]
)
