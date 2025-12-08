// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WindowsSwiftApp",
    products: [
        .executable(
            name: "WindowsSwiftApp",
            targets: ["WindowsSwiftApp"]
        )
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "WindowsSwiftApp",
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ]
        )
    ]
)