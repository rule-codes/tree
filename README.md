# tree

Use this package when you are writing a new tree storage layout, or code that should work over any tree regardless of its layout.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/tree", branch: "main")`
- `.product(name: "Tree", package: "tree")`
- `.product(name: "Tree Keyed", package: "tree")`
- `.product(name: "Tree N", package: "tree")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Tree` (library)
- `Tree Keyed` (library)
- `Tree N` (library)

## Traits

- `Dictionary`
- `Sequence`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Tree

- `__Tree` (struct)
- `__Tree.Error` (typealias)
- `__Tree.InsertPosition` (typealias)
- `__Tree.Position` (typealias)

### Tree_Keyed

- `__Tree.Diff` (typealias)
- `__Tree.Insert` (typealias)
- `__Tree.Key` (typealias)
- `__Tree.Keyed` (typealias)
- `__Tree.Value` (typealias)

### Tree_N

- `__Tree.Binary` (typealias)
- `__Tree.Builder` (typealias)
- `__Tree.ChildSlot` (typealias)
- `__Tree.N` (typealias)
- `__Tree.Nested` (typealias)
- `__Tree.Order` (typealias)
