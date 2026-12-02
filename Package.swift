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
        .library(
            name: "Tree Keyed",
            targets: ["Tree Keyed"]
        ),
        .library(
            name: "Tree Keyed Test Support",
            targets: ["Tree Keyed Test Support"]
        ),
        .library(
            name: "Tree N",
            targets: ["Tree N"]
        ),
        .library(
            name: "Tree N Test Support",
            targets: ["Tree N Test Support"]
        ),
    ],
    traits: [
        .trait(name: "Dictionary", description: "Tree Keyed: keyed trees, over Dictionary"),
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
        .package(
            url: "https://github.com/rule-codes/dictionary",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/hash-table",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/iterator",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/sequence",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/array",
            branch: "main"
        ),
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
        .target(
            name: "Tree Keyed",
            dependencies: [
                .target(name: "Tree"),
                .product(name: "Index", package: "index"),
                .product(name: "Dictionary", package: "dictionary", condition: .when(traits: ["Dictionary"])),
                .product(
                    name: "Dictionary Ordered Core",
                    package: "dictionary", condition: .when(traits: ["Dictionary"])),
                .product(
                    name: "Dictionary Ordered",
                    package: "dictionary", condition: .when(traits: ["Dictionary"])),
                .product(name: "Hash Indexed Primitive", package: "hash-table"),
                .product(name: "Hash Table Primitive", package: "hash-table"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Stack", package: "stack"),
                .product(name: "Queue", package: "queue"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Property", package: "property"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear Bounded Primitive", package: "buffer-linear"),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory Pool", package: "memory-allocation"),
                .product(name: "Memory Allocator", package: "memory-allocation"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Store", package: "store"),
            ],
            path: "Sources/Tree Keyed"
        ),
        .target(
            name: "Tree Keyed Test Support",
            dependencies: [
                .target(name: "Tree Keyed"),
                .product(name: "Index Test Support", package: "index"),
            ],
            path: "Tests/Tree Keyed Test Support"
        ),
        .testTarget(
            name: "Tree Keyed Tests",
            dependencies: [
                .target(name: "Tree Keyed"),
                .target(name: "Tree Keyed Test Support"),
            ],
            path: "Tests/Tree Keyed Tests"
        ),
        .target(
            name: "Tree N",
            dependencies: [
                .target(name: "Tree"),
                .product(name: "Index", package: "index"),
                .product(
                    name: "Ownership Shared Primitive",
                    package: "ownership-shared"
                ),
                .product(
                    name: "Buffer Linear Primitive",
                    package: "buffer-linear"
                ),
                .product(name: "Buffer Ring Primitive", package: "buffer-ring"),
                .product(name: "Stack", package: "stack"),
                .product(name: "Queue", package: "queue"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Sequence", package: "sequence"),
                .product(name: "Property", package: "property"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Buffer Linear Bounded Primitive", package: "buffer-linear"),
                .product(name: "Memory Allocator Pool", package: "memory-allocation"),
                .product(name: "Memory Pool", package: "memory-allocation"),
                .product(name: "Memory Allocator", package: "memory-allocation"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Store", package: "store"),
            ],
            path: "Sources/Tree N"
        ),
        .target(
            name: "Tree N Test Support",
            dependencies: [
                .target(name: "Tree N"),
                .product(name: "Index Test Support", package: "index"),
            ],
            path: "Tests/Tree N Test Support"
        ),
        .testTarget(
            name: "Tree N Tests",
            dependencies: [
                .target(name: "Tree N"),
                .target(name: "Tree N Test Support"),
                .product(name: "Array", package: "array"),
                .product(name: "Buffer", package: "buffer"),
                .product(name: "Sequence", package: "sequence"),
            ],
            path: "Tests/Tree N Tests"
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
