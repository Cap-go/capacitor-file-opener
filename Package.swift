// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CapgoCapacitorFileOpener",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "CapgoCapacitorFileOpener",
            targets: ["FileOpenerPlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor.git", from: "9.0.0")
    ],
    targets: [
        .target(
            name: "FileOpenerPlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor")
            ],
            path: "ios/Sources/FileOpenerPlugin"),
        .testTarget(
            name: "FileOpenerPluginTests",
            dependencies: ["FileOpenerPlugin"],
            path: "ios/Tests/FileOpenerPluginTests")
    ]
)
