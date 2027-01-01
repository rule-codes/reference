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
        .library(name: "Reference", targets: ["Reference"]),
        .library(name: "Reference Test Support", targets: ["Reference Test Support"]),
    ],
    dependencies: [.package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main")],
    targets: [
        .target(
            name: "Reference",
            dependencies: [],
            path: "Sources/Reference"
        ),
        .target(
            name: "Reference Test Support",
            dependencies: [
                .target(name: "Reference")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Reference Tests",
            dependencies: [
                .target(name: "Reference"),
                .target(name: "Reference Test Support"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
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
