// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "tree",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Tree",
            targets: ["Tree"]
        ),
        .library(
            name: "Tree Standard Library Integration",
            targets: ["Tree Standard Library Integration"]
        ),
        .library(
            name: "Tree Apple Foundation Integration",
            targets: ["Tree Apple Foundation Integration"]
        ),
    ],
    traits: [
        .trait(name: "Property", description: "Tree traversal and child property accessors.")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/property", branch: "main"),
        .package(url: "https://github.com/rule-codes/store", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/index",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/storage",
            branch: "main",
            traits: ["Generational", "Memory"]
        ),
        .package(
            url: "https://github.com/rule-codes/queue",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/stack",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/memory-allocation", branch: "main", traits: ["MemorySmall"]),
        .package(url: "https://github.com/rule-codes/buffer-ring", branch: "main"),
        .package(url: "https://github.com/rule-codes/buffer", branch: "main"),
        .package(url: "https://github.com/rule-codes/buffer-linear", branch: "main"),
        .package(url: "https://github.com/rule-codes/memory", branch: "main"),
        .package(url: "https://github.com/rule-codes/ownership-shared", branch: "main"),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
    ],
    targets: [
        .target(
            name: "Tree",
            dependencies: [
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),
                .product(name: "Property", package: "property", condition: .when(traits: ["Property"])),
                .product(name: "Queue", package: "queue"),
                .product(name: "Stack", package: "stack"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory Small", package: "memory-allocation"),
                .product(name: "Memory Allocator Protocol", package: "memory-allocation"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
            ]
        ),
        .target(
            name: "Tree Standard Library Integration",
            dependencies: [.target(name: "Tree")]
        ),
        .target(
            name: "Tree Apple Foundation Integration",
            dependencies: [
                .target(name: "Tree"),
                .target(name: "Tree Standard Library Integration"),
            ]
        ),
        .testTarget(
            name: "Tree Tests",
            dependencies: [
                .target(name: "Tree"),
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear Primitive", package: "buffer-linear"),
                .product(name: "Buffer Linear Bounded Primitive", package: "buffer-linear"),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory Pool", package: "memory-allocation"),
                .product(name: "Memory Allocator", package: "memory-allocation"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Ownership Shared Primitive", package: "ownership-shared"),
                .product(name: "Tagged", package: "tagged"),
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
