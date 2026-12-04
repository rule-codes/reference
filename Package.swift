// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "reference",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Reference", targets: ["Reference"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Reference",
            dependencies: [],
            path: "Sources/Reference"
        ),
        .testTarget(
            name: "Reference Tests",
            dependencies: [
                .target(name: "Reference")
            ],
            path: "Tests/Reference Tests"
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
