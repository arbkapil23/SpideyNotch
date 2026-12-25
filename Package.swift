// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "NotchPet",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "NotchPet", targets: ["NotchPet"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "NotchPet",
            dependencies: [],
            path: "Sources/NotchPet",
            resources: [
                .copy("Resources")
            ],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("IOKit"),
                .linkedFramework("Carbon")
            ]
        )
    ]
)
