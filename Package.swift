// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CapacitorWidgetImageStore",
    platforms: [.iOS(.v16)],
    products: [
        .library(
            name: "CapacitorWidgetImageStore",
            targets: ["WidgetImageStorePlugin"])
    ],
    dependencies: [
        .package(url: "https://github.com/ionic-team/capacitor.git", from: "9.0.0")
    ],
    targets: [
        .target(
            name: "WidgetImageStorePlugin",
            dependencies: [
                .product(name: "Capacitor", package: "capacitor")
            ],
            path: "ios/Sources/WidgetImageStorePlugin"),
        .testTarget(
            name: "WidgetImageStorePluginTests",
            dependencies: ["WidgetImageStorePlugin"],
            path: "ios/Tests/WidgetImageStorePluginTests")
    ]
)
