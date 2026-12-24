// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Glazier",
    platforms: [.macOS(.v26)],
    products: [
        .executable(name: "Glazier", targets: ["Glazier"]),
        .library(name: "NodaCanvas", targets: ["NodaCanvas"])
    ],
    targets: [
        .target(name: "NodaCore", path: "Vendor/Noda/Sources/NodaCore"),
        .target(name: "NodaCanvas", dependencies: ["NodaCore"], path: "Vendor/Noda/Sources/NodaCanvas"),
        .executableTarget(name: "Glazier", dependencies: ["NodaCanvas", "NodaCore"]),
        .testTarget(name: "GlazierTests", dependencies: ["Glazier"])
    ]
)
