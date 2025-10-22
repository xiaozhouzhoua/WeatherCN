// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "WeatherCN",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "WeatherCN", targets: ["WeatherCN"])
    ],
    targets: [
        .executableTarget(
            name: "WeatherCN",
            path: "Sources/WeatherCN"
        ),
    ]
)
