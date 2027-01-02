// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "ietf-rfc-4647",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 4647", targets: ["IETF RFC 4647"]),
        .library(name: "IETF RFC 4647 Test Support", targets: ["IETF RFC 4647 Test Support"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-bcp-47", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-5646", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 4647",
            dependencies: [
                .product(name: "IETF BCP 47", package: "ietf-bcp-47"),
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646"),
            ]
        ),
        .target(
            name: "IETF RFC 4647 Test Support",
            dependencies: [
                .target(name: "IETF RFC 4647")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "IETF RFC 4647 Tests",
            dependencies: [
                .target(name: "IETF RFC 4647 Test Support"),
                .target(name: "IETF RFC 4647"),
                .product(name: "IETF RFC 5646", package: "ietf-rfc-5646"),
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
