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
            name: "Tree Keyed",
            targets: ["Tree Keyed"]
        ),
        .library(
            name: "Tree N",
            targets: ["Tree N"]
        ),
    ],
    traits: [
        .trait(name: "Dictionary", description: "Tree Keyed: keyed trees, over Dictionary"),
        .trait(name: "Sequence", description: "Tree N: trees of n children, traversed as a Sequence"),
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
        .package(url: "https://github.com/rule-codes/buffer", branch: "main", traits: ["Linear", "Ring", "Sharing"]),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["MemorySmall"]),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/difference", branch: "main"),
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
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Tree",
            dependencies: [
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),
                .product(name: "Property", package: "property"),
                .product(name: "Queue", package: "queue"),
                .product(name: "Stack", package: "stack"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory Small", package: "memory"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Buffer Ring", package: "buffer"),
                .product(name: "Buffer Sharing", package: "buffer"),
            ]
        ),
        .testTarget(
            name: "Tree Tests",
            dependencies: [
                .target(name: "Tree"),
                .product(name: "Index", package: "index"),
                .product(name: "Store", package: "store"),
                .product(name: "Storage", package: "storage"),
                .product(name: "Memory", package: "memory"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .target(
            name: "Tree Keyed",
            dependencies: [
                .target(name: "Tree"),
                .product(name: "Index", package: "index", condition: .when(traits: ["Dictionary"])),
                .product(name: "Dictionary", package: "dictionary", condition: .when(traits: ["Dictionary"])),
                .product(name: "Dictionary Ordered", package: "dictionary", condition: .when(traits: ["Dictionary"])),
                .product(name: "Hash Table Indexed", package: "hash-table", condition: .when(traits: ["Dictionary"])),
                .product(name: "Hash Table", package: "hash-table", condition: .when(traits: ["Dictionary"])),
                .product(name: "Buffer Sharing", package: "buffer", condition: .when(traits: ["Dictionary"])),
                .product(name: "Buffer Linear", package: "buffer", condition: .when(traits: ["Dictionary"])),
                .product(name: "Buffer Ring", package: "buffer", condition: .when(traits: ["Dictionary"])),
                .product(name: "Stack", package: "stack", condition: .when(traits: ["Dictionary"])),
                .product(name: "Queue", package: "queue", condition: .when(traits: ["Dictionary"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Dictionary"])),
                .product(name: "Sequence", package: "sequence", condition: .when(traits: ["Dictionary"])),
                .product(name: "Storage", package: "storage", condition: .when(traits: ["Dictionary"])),
                .product(name: "Buffer", package: "buffer", condition: .when(traits: ["Dictionary"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["Dictionary"])),
                .product(name: "Store", package: "store", condition: .when(traits: ["Dictionary"])),
                .product(name: "Difference", package: "difference", condition: .when(traits: ["Dictionary"])),
            ],
            path: "Sources/Tree Keyed"
        ),
        .testTarget(
            name: "Tree Keyed Tests",
            dependencies: [
                .target(name: "Tree Keyed"),
                .product(name: "Difference", package: "difference", condition: .when(traits: ["Dictionary"])),
                .product(name: "Index", package: "index", condition: .when(traits: ["Dictionary"])),
                .product(name: "Index Test Support", package: "index", condition: .when(traits: ["Dictionary"])),
                .product(name: "Sequence", package: "sequence", condition: .when(traits: ["Dictionary"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Dictionary"])),
            ],
            path: "Tests/Tree Keyed Tests"
        ),
        .target(
            name: "Tree N",
            dependencies: [
                .target(name: "Tree"),
                .product(name: "Index", package: "index", condition: .when(traits: ["Sequence"])),
                .product(name: "Buffer Sharing", package: "buffer", condition: .when(traits: ["Sequence"])),
                .product(name: "Buffer Linear", package: "buffer", condition: .when(traits: ["Sequence"])),
                .product(name: "Buffer Ring", package: "buffer", condition: .when(traits: ["Sequence"])),
                .product(name: "Stack", package: "stack", condition: .when(traits: ["Sequence"])),
                .product(name: "Queue", package: "queue", condition: .when(traits: ["Sequence"])),
                .product(name: "Iterator", package: "iterator", condition: .when(traits: ["Sequence"])),
                .product(name: "Sequence", package: "sequence", condition: .when(traits: ["Sequence"])),
                .product(name: "Property", package: "property", condition: .when(traits: ["Sequence"])),
                .product(name: "Storage", package: "storage", condition: .when(traits: ["Sequence"])),
                .product(name: "Buffer", package: "buffer", condition: .when(traits: ["Sequence"])),
                .product(name: "Memory", package: "memory", condition: .when(traits: ["Sequence"])),
                .product(name: "Store", package: "store", condition: .when(traits: ["Sequence"])),
            ],
            path: "Sources/Tree N"
        ),
        .testTarget(
            name: "Tree N Tests",
            dependencies: [
                .target(name: "Tree N"),
                .product(name: "Index", package: "index", condition: .when(traits: ["Sequence"])),
                .product(name: "Index Test Support", package: "index", condition: .when(traits: ["Sequence"])),
                .product(name: "Array", package: "array", condition: .when(traits: ["Sequence"])),
                .product(name: "Buffer", package: "buffer", condition: .when(traits: ["Sequence"])),
                .product(name: "Sequence", package: "sequence", condition: .when(traits: ["Sequence"])),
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
