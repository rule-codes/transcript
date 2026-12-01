// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "transcript",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Transcript", targets: ["Transcript"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/rational", branch: "main"),
        .package(url: "https://github.com/rule-codes/rate", branch: "main"),
        .package(url: "https://github.com/rule-codes/interval", branch: "main"),
        .package(url: "https://github.com/rule-codes/ordinal", branch: "main"),
    ],
    targets: [
        .target(
            name: "Transcript",
            dependencies: [
                .product(name: "Rational", package: "rational"),
                .product(name: "Rate", package: "rate"),
                .product(name: "Interval", package: "interval"),
                .product(name: "Ordinal", package: "ordinal"),
            ]
        ),
        .testTarget(
            name: "Transcript Tests",
            dependencies: [
                .target(name: "Transcript")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
