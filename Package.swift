// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "CompatPrint",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "CompatPrint", targets: ["CompatPrint"])],
    targets: [
        .executableTarget(name: "CompatPrint"),
        .testTarget(name: "CompatPrintTests", dependencies: ["CompatPrint"])
    ]
)
