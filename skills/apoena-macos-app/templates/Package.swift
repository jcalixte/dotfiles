// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "{{EXECUTABLE}}",
    platforms: [.macOS(.v14)],
    targets: [
        // SwiftPM cannot link an executable target into a test target, so everything tested
        // lives here.
        .target(
            name: "{{EXECUTABLE}}Core",
            path: "Sources/{{EXECUTABLE}}Core",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .executableTarget(
            name: "{{EXECUTABLE}}",
            dependencies: ["{{EXECUTABLE}}Core"],
            path: "Sources/{{EXECUTABLE}}",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .testTarget(
            name: "{{EXECUTABLE}}CoreTests",
            dependencies: ["{{EXECUTABLE}}Core"],
            path: "Tests/{{EXECUTABLE}}CoreTests",
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
    ]
)
