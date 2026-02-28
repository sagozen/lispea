// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Lispea",
    platforms: [
        .macOS(.v12)
    ],
    products: [
        .executable(name: "Lispea", targets: ["Lispea"])
    ],
    targets: [
        .executableTarget(
            name: "Lispea",
            dependencies: [],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("Vision"),
                .linkedFramework("Combine"),
                .linkedFramework("CoreGraphics")
            ]
        )
    ]
)
