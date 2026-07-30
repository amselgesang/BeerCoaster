// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BeerMateCore",
    platforms: [
        .iOS(.v18),
        .watchOS(.v11),
        .macOS(.v14)
    ],
    products: [
        .library(name: "BeerMateCore", targets: ["BeerMateCore"])
    ],
    targets: [
        .target(name: "BeerMateCore"),
        .testTarget(
            name: "BeerMateCoreTests",
            dependencies: ["BeerMateCore"]
        )
    ]
)
