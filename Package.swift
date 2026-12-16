// swift-tools-version:6.2
import PackageDescription

let package = Package(
    name: "Clipt",
    platforms: [.macOS(.v26)],
    products: [
        .executable(name: "Clipt", targets: ["Clipt"])
    ],
    targets: [
        .target(name: "CliptCore"),
        .executableTarget(name: "Clipt", dependencies: ["CliptCore"]),
        .testTarget(name: "CliptCoreTests", dependencies: ["CliptCore"]),
    ]
)
