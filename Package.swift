// swift-tools-version: 6.4
import PackageDescription

let package = Package(
    name: "titling",
    platforms: [.macOS(.v27), .iOS(.v27), .tvOS(.v27), .watchOS(.v27), .visionOS(.v27)],
    products: [
        .library(name: "Titling", targets: ["Titling"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/formatter", branch: "main", traits: ["Number"]),
        .package(url: "https://github.com/rule-codes/picture", branch: "main", traits: ["CPU", "Coder", "Drawing", "Metal", "PNG", "FileCache"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
        .package(url: "https://github.com/rule-codes/iso-14496-22", branch: "main"),
        .package(url: "https://github.com/rule-codes/threefry", branch: "main"),
        .package(url: "https://github.com/rule-codes/timeline", branch: "main"),
    ],
    targets: [
        .target(
            name: "Titling",
            dependencies: [
                .product(name: "Product Macro", package: "product"),
                .product(name: "Formatter", package: "formatter"),
                .product(name: "Picture", package: "picture"),
                .product(name: "Standard Library Extensions", package: "standard-library-extensions"),
                .product(name: "Threefry", package: "threefry"),
                .product(name: "Timeline", package: "timeline"),
            ]
        ),
        .testTarget(
            name: "Titling Tests",
            dependencies: [
                .target(name: "Titling"),
                .product(name: "ISO 14496-22 Test Support", package: "iso-14496-22"),
                .product(name: "Picture", package: "picture"),
                .product(name: "Picture Test Support", package: "picture"),
                .product(name: "Threefry", package: "threefry"),
                .product(name: "Timeline", package: "timeline"),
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
