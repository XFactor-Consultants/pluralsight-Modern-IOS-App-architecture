// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TaskFlowCore",
    platforms: [.iOS(.v18)],
    products: [
        .library(name: "TaskFlowCore", targets: ["TaskFlowCore"])
        ],
    targets: [
        .target(name: "TaskFlowCore")
        ]
)
