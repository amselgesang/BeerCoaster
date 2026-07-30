// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BeerCoasterCore",
    platforms: [
        .iOS(.v18),
        .watchOS(.v11),
        .macOS(.v14)
    ],
    products: [
        .library(name: "BeerCoasterCore", targets: ["BeerCoasterCore"])
    ],
    targets: [
        .target(name: "BeerCoasterCore"),
        .testTarget(
            name: "BeerCoasterCoreTests",
            dependencies: ["BeerCoasterCore"]
        )
    ]
)
