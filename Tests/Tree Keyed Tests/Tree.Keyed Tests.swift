#if Dictionary
    import Index_Test_Support
    import Sequence
    import Testing

    @testable import Tree_Keyed

    private typealias KeyedInsertPosition = __Tree<__TreeColumn.Keyed<Int, String>>.Insert.Position

    @Suite
    struct `Tree.Keyed Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
        @Suite(.serialized) struct Performance {}
    }

    extension `Tree.Keyed Tests`.Unit {

        @Test
        func `empty tree has nil root and zero count`() {
            let tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            #expect(tree.isEmpty)
            #expect(tree.count == 0)
            #expect(tree.root == nil)
            #expect(tree.height == nil)
        }

        @Test
        func `insert root stores value and updates count`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(42, at: KeyedInsertPosition.root)

            #expect(!tree.isEmpty)
            #expect(tree.count == 1)
            #expect(tree.root == root)
            #expect(tree.peek(at: root) == 42)
            #expect(tree.height == 0)
        }

        @Test
        func `insert children by key stores values at correct positions`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let left = try tree.insert(1, at: .child(of: root, key: "left"))
            let right = try tree.insert(2, at: .child(of: root, key: "right"))

            #expect(tree.count == 3)
            #expect(tree.peek(at: root) == 0)
            #expect(tree.peek(at: left) == 1)
            #expect(tree.peek(at: right) == 2)
        }

        @Test
        func `remove leaf returns value and decrements count`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let child = try tree.insert(1, at: .child(of: root, key: "child"))

            let removed = try tree.remove(at: child)
            #expect(removed == 1)
            #expect(tree.count == 1)
            #expect(tree.child.at("child", of: root) == nil)
        }

        @Test
        func `remove subtree removes all descendant nodes`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let child = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: child, key: "b"))
            _ = try tree.insert(3, at: .child(of: child, key: "c"))

            #expect(tree.count == 4)
            try tree.prune(at: child)
            #expect(tree.count == 1)
            #expect(tree.child.at("a", of: root) == nil)
        }

        @Test
        func `clear empties tree and resets root`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            _ = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: root, key: "b"))

            tree.clear()
            #expect(tree.isEmpty)
            #expect(tree.count == 0)
            #expect(tree.root == nil)
        }

        @Test
        func `height increases with depth`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            #expect(tree.height == 0)

            let child = try tree.insert(1, at: .child(of: root, key: "a"))
            #expect(tree.height == 1)

            _ = try tree.insert(2, at: .child(of: child, key: "b"))
            #expect(tree.height == 2)
        }

        @Test
        func `update replaces value at position`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)

            try tree.update(at: root, 99)
            #expect(tree.peek(at: root) == 99)
        }

        @Test
        func `parent returns parent position or nil for root`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let child = try tree.insert(1, at: .child(of: root, key: "a"))

            #expect(tree.parent(of: child) == root)
            #expect(tree.parent(of: root) == nil)
        }

        @Test
        func `child returns position for existing key or nil`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let left = try tree.insert(1, at: .child(of: root, key: "left"))
            let right = try tree.insert(2, at: .child(of: root, key: "right"))

            #expect(tree.child.at("left", of: root) == left)
            #expect(tree.child.at("right", of: root) == right)
            #expect(tree.child.at("nonexistent", of: root) == nil)
        }

        @Test
        func `key returns parent key or nil for root`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let child = try tree.insert(1, at: .child(of: root, key: "mykey"))

            #expect(tree.key(of: child) == "mykey")
            #expect(tree.key(of: root) == nil)
        }

        @Test
        func `isLeaf returns true for childless nodes`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            #expect(tree.isLeaf(root))

            let child = try tree.insert(1, at: .child(of: root, key: "a"))
            #expect(!tree.isLeaf(root))
            #expect(tree.isLeaf(child))
        }

        @Test
        func `childCount returns number of direct children`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            #expect(tree.child.count(of: root) == 0)

            _ = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: root, key: "b"))
            _ = try tree.insert(3, at: .child(of: root, key: "c"))
            #expect(tree.child.count(of: root) == 3)
        }

        @Test
        func `forEachChild iterates children in insertion order`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            _ = try tree.insert(1, at: .child(of: root, key: "x"))
            _ = try tree.insert(2, at: .child(of: root, key: "y"))
            _ = try tree.insert(3, at: .child(of: root, key: "z"))

            var keys: [String] = []
            var values: [Int] = []
            tree.children(of: root) { key, pos in
                keys.append(key)
                if let v = tree.peek(at: pos) {
                    values.append(v)
                }
            }

            #expect(keys == ["x", "y", "z"])
            #expect(values == [1, 2, 3])
        }

        @Test
        func `keyPath reconstructs path from root to node`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let a = try tree.insert(1, at: .child(of: root, key: "a"))
            let b = try tree.insert(2, at: .child(of: a, key: "b"))
            let c = try tree.insert(3, at: .child(of: b, key: "c"))

            #expect(tree.path(to: root) == [])
            #expect(tree.path(to: a) == ["a"])
            #expect(tree.path(to: b) == ["a", "b"])
            #expect(tree.path(to: c) == ["a", "b", "c"])
        }

        @Test
        func `position at key path resolves to correct node`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let a = try tree.insert(1, at: .child(of: root, key: "a"))
            let b = try tree.insert(2, at: .child(of: a, key: "b"))

            #expect(tree.position(at: [] as [String]) == root)
            #expect(tree.position(at: ["a"]) == a)
            #expect(tree.position(at: ["a", "b"]) == b)
            #expect(tree.position(at: ["nonexistent"]) == nil)
            #expect(tree.position(at: ["a", "nonexistent"]) == nil)
        }

        @Test
        func `value at key path returns stored value`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let a = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: a, key: "b"))

            #expect(tree.value(at: [] as [String]) == 0)
            #expect(tree.value(at: ["a"]) == 1)
            #expect(tree.value(at: ["a", "b"]) == 2)
            #expect(tree.value(at: ["missing"]) == nil)
        }

        @Test
        func `update at key path replaces value`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let a = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: a, key: "b"))

            try tree.update(99, at: ["a", "b"])
            #expect(tree.value(at: ["a", "b"]) == 99)
        }

        @Test
        func `insert at key path creates intermediate nodes`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            _ = try tree.insert(0, at: KeyedInsertPosition.root)

            let pos = try tree.insert(42, at: ["a", "b", "c"]) { _ in -1 }

            #expect(tree.peek(at: pos) == 42)
            #expect(tree.value(at: ["a"]) == -1)
            #expect(tree.value(at: ["a", "b"]) == -1)
            #expect(tree.value(at: ["a", "b", "c"]) == 42)
        }

        @Test
        func `insert at key path creates root when tree is empty`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()

            let pos = try tree.insert(42, at: ["a"]) { _ in 0 }
            #expect(tree.peek(at: pos) == 42)
            #expect(tree.root != nil)
            #expect(tree.value(at: ["a"]) == 42)
        }

        @Test
        func `forEachPreOrder visits nodes depth-first root-first`() throws {
            let tree = try makeTestTree()
            var result: [Int] = []
            tree.forEach.pre { value in
                result.append(value)
            }
            #expect(result == [0, 1, 3, 4, 2])
        }

        @Test
        func `forEachPostOrder visits nodes depth-first children-first`() throws {
            let tree = try makeTestTree()
            var result: [Int] = []
            tree.forEach.post { value in
                result.append(value)
            }
            #expect(result == [3, 4, 1, 2, 0])
        }

        @Test
        func `forEachLevelOrder visits nodes breadth-first`() throws {
            let tree = try makeTestTree()
            var result: [Int] = []
            tree.forEach.level { value in
                result.append(value)
            }
            #expect(result == [0, 1, 2, 3, 4])
        }

        @Test
        func `preOrder sequence produces depth-first root-first values`() throws {
            let tree = try makeTestTree()
            let result = tree.order.pre.collect()
            #expect(result == [0, 1, 3, 4, 2])
        }

        @Test
        func `postOrder sequence produces depth-first children-first values`() throws {
            let tree = try makeTestTree()
            let result = tree.order.post.collect()
            #expect(result == [3, 4, 1, 2, 0])
        }

        @Test
        func `levelOrder sequence produces breadth-first values`() throws {
            let tree = try makeTestTree()
            let result = tree.order.level.collect()
            #expect(result == [0, 1, 2, 3, 4])
        }

        @Test
        func `map transforms all values preserving structure`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(1, at: KeyedInsertPosition.root)
            _ = try tree.insert(2, at: .child(of: root, key: "a"))
            _ = try tree.insert(3, at: .child(of: root, key: "b"))

            let doubled = tree.map { $0 * 2 }
            #expect(doubled.order.pre.collect() == [2, 4, 6])
        }

        @Test
        func `map preserves key path structure`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let a = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: a, key: "b"))

            let mapped = tree.map { String($0) }
            #expect(mapped.value(at: ["a", "b"]) == "2")
            #expect(mapped.value(at: ["a"]) == "1")
        }

        @Test
        func `map with key path includes path in transform`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let a = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: a, key: "b"))

            let mapped = tree.map { (path: [String], value: Int) -> String in
                "\(path.joined(separator: "/")):\(value)"
            }
            #expect(mapped.value(at: [] as [String]) == ":0")
            #expect(mapped.value(at: ["a"]) == "a:1")
            #expect(mapped.value(at: ["a", "b"]) == "a/b:2")
        }

        @Test
        func `error descriptions are non-empty`() {
            let errors: [__TreeKeyedError<String>] = [
                .invalidPosition,
                .rootOccupied,
                .keyOccupied("test"),
                .cannotRemoveNonLeaf,
            ]

            for error in errors {
                #expect(!error.description.isEmpty)
            }
        }
    }

    extension `Tree.Keyed Tests`.Unit {

        private func makeTestTree() throws(__Tree<__TreeColumn.Keyed<Int, String>>.Error) -> __Tree<__TreeColumn.Keyed<Int, String>> {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let left = try tree.insert(1, at: .child(of: root, key: "L"))
            _ = try tree.insert(2, at: .child(of: root, key: "R"))
            _ = try tree.insert(3, at: .child(of: left, key: "LL"))
            _ = try tree.insert(4, at: .child(of: left, key: "LR"))
            return tree
        }
    }

    extension `Tree.Keyed Tests`.`Edge Case` {

        @Test
        func `insert throws rootOccupied when root already exists`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            _ = try tree.insert(1, at: KeyedInsertPosition.root)

            #expect {
                try tree.insert(2, at: KeyedInsertPosition.root)
            } throws: { error in
                guard let e = error as? __TreeKeyedError<String>,
                    case .rootOccupied = e
                else { return false }
                return true
            }
        }

        @Test
        func `insert throws keyOccupied when child key exists`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            _ = try tree.insert(1, at: .child(of: root, key: "child"))

            #expect {
                try tree.insert(2, at: .child(of: root, key: "child"))
            } throws: { error in
                guard let keyedError = error as? __TreeKeyedError<String> else { return false }
                switch keyedError {
                case .keyOccupied(let key):
                    return key == "child"

                default:
                    return false
                }
            }
        }

        @Test
        func `remove throws cannotRemoveNonLeaf for node with children`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            _ = try tree.insert(1, at: .child(of: root, key: "child"))

            #expect {
                try tree.remove(at: root)
            } throws: { error in

                guard let e = error as? __TreeError,
                    case .cannotRemoveNonLeaf = e
                else { return false }
                return true
            }
        }

        @Test
        func `stale position returns nil for peek after remove`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let child = try tree.insert(1, at: .child(of: root, key: "a"))

            _ = try tree.remove(at: child)
            #expect(tree.peek(at: child) == nil)
        }

        @Test
        func `stale position returns nil for navigation after remove`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let child = try tree.insert(1, at: .child(of: root, key: "a"))

            _ = try tree.remove(at: child)
            #expect(tree.parent(of: child) == nil)
            #expect(tree.isLeaf(child) == false)
        }

        @Test
        func `stale position throws invalidPosition on insert`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let child = try tree.insert(1, at: .child(of: root, key: "a"))

            _ = try tree.remove(at: child)

            #expect {
                try tree.insert(2, at: .child(of: child, key: "b"))
            } throws: { error in
                guard let e = error as? __TreeKeyedError<String>,
                    case .invalidPosition = e
                else { return false }
                return true
            }
        }

        @Test
        func `empty tree traversal produces no values`() {
            let tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            var count = 0
            tree.forEach.pre { _ in count += 1 }
            #expect(count == 0)
            #expect(tree.order.pre.collect().isEmpty)
        }

        @Test
        func `single node traversal produces one value for all orders`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            _ = try tree.insert(42, at: KeyedInsertPosition.root)
            #expect(tree.order.pre.collect() == [42])
            #expect(tree.order.post.collect() == [42])
            #expect(tree.order.level.collect() == [42])
        }

        @Test
        func `compactMap drops entire tree when root is filtered`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(1, at: KeyedInsertPosition.root)
            _ = try tree.insert(2, at: .child(of: root, key: "a"))
            _ = try tree.insert(3, at: .child(of: root, key: "b"))

            let filtered = tree.compactMap { $0 % 2 == 0 ? $0 : nil }
            #expect(filtered.isEmpty)
        }
    }

    extension `Tree.Keyed Tests`.Integration {

        @Test
        func `copy-on-write preserves original after mutation of copy`() throws {
            var tree1 = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree1.insert(0, at: KeyedInsertPosition.root)
            _ = try tree1.insert(1, at: .child(of: root, key: "a"))

            var tree2 = tree1

            try tree2.update(at: root, 99)

            #expect(tree1.peek(at: root) == 0)
            #expect(tree2.peek(at: root) == 99)
        }

        @Test
        func `zip produces structural intersection of two trees`() throws {
            var lhs = __Tree<__TreeColumn.Keyed<Int, String>>()
            let lRoot = try lhs.insert(1, at: KeyedInsertPosition.root)
            _ = try lhs.insert(2, at: .child(of: lRoot, key: "a"))
            _ = try lhs.insert(3, at: .child(of: lRoot, key: "b"))

            var rhs = __Tree<__TreeColumn.Keyed<String, String>>()
            let rRoot = try rhs.insert("x", at: KeyedInsertPosition.root)
            _ = try rhs.insert("y", at: .child(of: rRoot, key: "a"))
            _ = try rhs.insert("z", at: .child(of: rRoot, key: "b"))

            let zipped = zip(lhs, rhs)
            #expect(zipped.count == 3)

            var values: [(Int, String)] = []
            zipped.forEach.pre { pair in
                values.append(pair)
            }
            #expect(values.count == 3)
            #expect(values[0].0 == 1 && values[0].1 == "x")
            #expect(values[1].0 == 2 && values[1].1 == "y")
            #expect(values[2].0 == 3 && values[2].1 == "z")
        }

        @Test
        func `zip drops non-overlapping branches`() throws {
            var lhs = __Tree<__TreeColumn.Keyed<Int, String>>()
            let lRoot = try lhs.insert(1, at: KeyedInsertPosition.root)
            _ = try lhs.insert(2, at: .child(of: lRoot, key: "a"))
            _ = try lhs.insert(3, at: .child(of: lRoot, key: "b"))

            var rhs = __Tree<__TreeColumn.Keyed<Int, String>>()
            let rRoot = try rhs.insert(10, at: KeyedInsertPosition.root)
            _ = try rhs.insert(20, at: .child(of: rRoot, key: "a"))

            let zipped = zip(lhs, rhs)
            #expect(zipped.count == 2)
        }

        @Test
        func `zip with empty tree produces empty result`() throws {
            var lhs = __Tree<__TreeColumn.Keyed<Int, String>>()
            _ = try lhs.insert(1, at: KeyedInsertPosition.root)
            let rhs = __Tree<__TreeColumn.Keyed<Int, String>>()

            let zipped = zip(lhs, rhs)
            #expect(zipped.isEmpty)
        }

        @Test
        func `prune removes matching subtrees and preserves others`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let a = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: a, key: "deep"))
            _ = try tree.insert(10, at: .child(of: root, key: "b"))

            tree.prune { $0 >= 10 }

            #expect(tree.count == 3)
            #expect(tree.child.at("b", of: root) == nil)
            #expect(tree.child.at("a", of: root) != nil)
        }

        @Test
        func `prune entire tree removes all nodes`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            _ = try tree.insert(1, at: KeyedInsertPosition.root)

            tree.prune { _ in true }
            #expect(tree.isEmpty)
        }

        @Test
        func `prune with false predicate preserves all nodes`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            _ = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: root, key: "b"))

            tree.prune { _ in false }
            #expect(tree.count == 3)
        }

        @Test
        func `compactMap keeps surviving branches with transformed values`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            _ = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(2, at: .child(of: root, key: "b"))

            let filtered = tree.compactMap { $0 != 1 ? $0 * 10 : nil }
            #expect(filtered.order.pre.collect() == [0, 20])
        }
    }

    private func makeGraphParityTree() throws(__Tree<__TreeColumn.Keyed<Int, String>>.Error) -> __Tree<__TreeColumn.Keyed<Int, String>> {
        var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
        let root = try tree.insert(0, at: KeyedInsertPosition.root)
        let a = try tree.insert(1, at: .child(of: root, key: "a"))
        _ = try tree.insert(10, at: .child(of: a, key: "x"))
        _ = try tree.insert(11, at: .child(of: a, key: "y"))
        let b = try tree.insert(2, at: .child(of: root, key: "b"))
        _ = try tree.insert(20, at: .child(of: b, key: "z"))
        return tree
    }

    extension `Tree.Keyed Tests`.Unit {

        @Test
        func `forEach visits all nodes in pre-order with key paths`() throws {
            let tree = try makeGraphParityTree()
            var visited: [([String], Int)] = []
            tree.forEach { path, value in
                visited.append((path, value))
            }

            #expect(visited.count == 6)
            #expect(visited[0].0 == [] && visited[0].1 == 0)
            #expect(visited[1].0 == ["a"] && visited[1].1 == 1)
            #expect(visited[2].0 == ["a", "x"] && visited[2].1 == 10)
            #expect(visited[3].0 == ["a", "y"] && visited[3].1 == 11)
            #expect(visited[4].0 == ["b"] && visited[4].1 == 2)
            #expect(visited[5].0 == ["b", "z"] && visited[5].1 == 20)
        }

        @Test
        func `forEach with typed throw propagates error`() throws {
            let tree = try makeGraphParityTree()

            struct StopError: Swift::Error {}

            #expect(throws: StopError.self) {
                try tree.forEach { (_: [String], value: Int) throws(StopError) in
                    if value == 10 { throw StopError() }
                }
            }
        }

        @Test
        func `map with recursivelyApply broadcasts value to all descendants`() throws {
            let tree = try makeGraphParityTree()

            let result = tree.map {
                (path: [String], value: Int) -> (Int, recursivelyApply: Bool) in
                if path == ["a"] {
                    return (-1, recursivelyApply: true)
                }
                return (value, recursivelyApply: false)
            }

            #expect(result.value(at: [] as [String]) == 0)
            #expect(result.value(at: ["a"]) == -1)
            #expect(result.value(at: ["a", "x"]) == -1)
            #expect(result.value(at: ["a", "y"]) == -1)
            #expect(result.value(at: ["b"]) == 2)
            #expect(result.value(at: ["b", "z"]) == 20)
        }

        @Test
        func `map with key path and typed throws transforms values`() throws {
            let tree = try makeGraphParityTree()

            struct MapError: Swift::Error {}

            let result = try tree.map { (path: [String], value: Int) throws(MapError) -> String in
                "\(path.joined(separator: "/")):\(value)"
            }

            #expect(result.value(at: [] as [String]) == ":0")
            #expect(result.value(at: ["a"]) == "a:1")
            #expect(result.value(at: ["a", "x"]) == "a/x:10")
            #expect(result.value(at: ["b", "z"]) == "b/z:20")
        }

        @Test
        func `compactMap with key path filters nodes and preserves structure`() throws {
            let tree = try makeGraphParityTree()

            let result = tree.compactMap { (_: [String], value: Int) -> Int? in
                value >= 10 ? value : nil
            }

            #expect(result.isEmpty)
        }

        @Test
        func `compactMap with recursivelyApply broadcasts and filters`() throws {
            let tree = try makeGraphParityTree()

            let result = tree.compactMap {
                (path: [String], value: Int) -> (Int, recursivelyApply: Bool)? in
                if path == ["b"] { return nil }
                if path == ["a"] { return (99, recursivelyApply: true) }
                return (value, recursivelyApply: false)
            }

            #expect(result.value(at: [] as [String]) == 0)
            #expect(result.value(at: ["a"]) == 99)
            #expect(result.value(at: ["a", "x"]) == 99)
            #expect(result.value(at: ["a", "y"]) == 99)
            #expect(result.value(at: ["b"]) == nil)
            #expect(result.value(at: ["b", "z"]) == nil)
        }

        @Test
        func `values along yields values along valid key path`() throws {
            let tree = try makeGraphParityTree()

            let result = Swift::Array(tree.values(along: ["a", "x"]))
            #expect(result == [1, 10] as [Int?])
        }
    }

    extension `Tree.Keyed Tests`.`Edge Case` {

        @Test
        func `forEach on empty tree does not call body`() {
            let tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            var count = 0
            tree.forEach { (_: [String], _: Int) in count += 1 }
            #expect(count == 0)
        }

        @Test
        func `map recursivelyApply on root broadcasts to entire tree`() throws {
            let tree = try makeGraphParityTree()

            let result = tree.map { (path: [String], _: Int) -> (Int, recursivelyApply: Bool) in
                if path.isEmpty { return (-1, recursivelyApply: true) }
                return (0, recursivelyApply: false)
            }

            #expect(result.value(at: [] as [String]) == -1)
            #expect(result.value(at: ["a"]) == -1)
            #expect(result.value(at: ["a", "x"]) == -1)
            #expect(result.value(at: ["a", "y"]) == -1)
            #expect(result.value(at: ["b"]) == -1)
            #expect(result.value(at: ["b", "z"]) == -1)
        }

        @Test
        func `compactMap with key path returns empty tree when root is filtered out`() throws {
            let tree = try makeGraphParityTree()

            let result = tree.compactMap { (_: [String], _: Int) -> Int? in
                nil
            }

            #expect(result.isEmpty)
        }

        @Test
        func `values along returns nils after missing key`() throws {
            let tree = try makeGraphParityTree()

            let result = Swift::Array(tree.values(along: ["a", "missing", "deeper"]))
            #expect(result.count == 3)
            #expect(result[0] == 1)
            #expect(result[1] == nil)
            #expect(result[2] == nil)
        }

        @Test
        func `values along on empty tree returns empty sequence`() {
            let tree = __Tree<__TreeColumn.Keyed<Int, String>>()

            let result = Swift::Array(tree.values(along: ["a", "b"]))
            #expect(result.isEmpty)
        }
    }

    extension `Tree.Keyed Tests`.Integration {

        @Test(.timeLimit(.minutes(1)))
        func `forEach async visits all nodes with correct key paths`() async throws {
            let tree = try makeGraphParityTree()
            var visited: [([String], Int)] = []

            await tree.forEach { (path: [String], value: Int) async in
                visited.append((path, value))
            }

            #expect(visited.count == 6)
            #expect(visited[0].0 == [] && visited[0].1 == 0)
            #expect(visited[1].0 == ["a"] && visited[1].1 == 1)
            #expect(visited[4].0 == ["b"] && visited[4].1 == 2)
        }

        @Test(.timeLimit(.minutes(1)))
        func `map async with recursivelyApply matches sync behavior`() async throws {
            let tree = try makeGraphParityTree()

            let result = await tree.map {
                (path: [String], value: Int) async -> (Int, recursivelyApply: Bool) in
                if path == ["a"] {
                    return (-1, recursivelyApply: true)
                }
                return (value, recursivelyApply: false)
            }

            #expect(result.value(at: [] as [String]) == 0)
            #expect(result.value(at: ["a"]) == -1)
            #expect(result.value(at: ["a", "x"]) == -1)
            #expect(result.value(at: ["a", "y"]) == -1)
            #expect(result.value(at: ["b"]) == 2)
            #expect(result.value(at: ["b", "z"]) == 20)
        }
    }

    extension `Tree.Keyed Tests`.Unit {

        @Test
        func `init with rootValue creates single-node tree`() {
            let tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 42)
            #expect(!tree.isEmpty)
            #expect(tree.count == 1)
            #expect(tree.root != nil)
            #expect(tree.value == 42)
        }

        @Test
        func `rootValue returns root value and nil for empty tree`() throws {
            let empty = __Tree<__TreeColumn.Keyed<Int, String>>()
            #expect(empty.value == nil)

            let tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 99)
            #expect(tree.value == 99)
        }

        @Test
        func `rootValue setter updates existing root`() {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 1)
            tree.value = 2
            #expect(tree.value == 2)
        }

        @Test
        func `rootValue setter creates root when tree is empty`() {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            tree.value = 42
            #expect(tree.value == 42)
            #expect(tree.count == 1)
        }

        @Test
        func `sparse subscript get returns value at key path`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int?, String>>()
            try tree.insert(10, at: ["a", "x"], intermediateValue: { _ in nil })
            try tree.insert(20, at: ["b"], intermediateValue: { _ in nil })

            #expect(tree[["a", "x"]] == 10)
            #expect(tree[["b"]] == 20)
            #expect(tree[["c"]] == nil)
        }

        @Test
        func `sparse subscript set creates intermediates with nil`() {
            var tree = __Tree<__TreeColumn.Keyed<Int?, String>>()
            tree[["a", "b", "c"]] = 42

            #expect(tree[["a", "b", "c"]] == 42)
            #expect(tree[["a"]] == nil)
            #expect(tree[["a", "b"]] == nil)
            #expect(tree.count == 4)
        }

        @Test
        func `sparse subscript optional chaining mutation works`() {
            var tree = __Tree<__TreeColumn.Keyed<[Int]?, String>>()
            tree[["data"]] = [1, 2, 3]

            tree[["data"]]?.append(4)

            #expect(tree[["data"]] == [1, 2, 3, 4])
        }

        @Test
        func `subscripts take a key path as separate keys`() throws {
            var sparse = __Tree<__TreeColumn.Keyed<Int?, String>>()
            sparse["a", "b"] = 42
            #expect(sparse["a", "b"] == 42)
            #expect(sparse[["a", "b"]] == 42)

            let dense = try makeGraphParityTree()
            #expect(dense["a", "x"] == 10)
        }

        @Test(.timeLimit(.minutes(1)))
        func `async map and compactMap give what the sync ones give`() async throws {
            let tree = try makeGraphParityTree()

            let mapped = await tree.map { (path: [String], value: Int) async -> Int in value + path.count }
            let mappedSync = tree.map { (path: [String], value: Int) -> Int in value + path.count }
            #expect(try #require(mapped.value(at: ["a", "x"])) == 12)
            #expect(__Tree<__TreeColumn.Keyed<Int, String>>.diff(from: mapped, to: mappedSync).operations.isEmpty)

            let kept = await tree.compactMap { (path: [String], value: Int) async -> Int? in path == ["a"] ? nil : value }
            let keptSync = tree.compactMap { (path: [String], value: Int) -> Int? in path == ["a"] ? nil : value }
            #expect(kept.value(at: ["a", "x"]) == nil)
            #expect(kept.count < tree.count)
            #expect(__Tree<__TreeColumn.Keyed<Int, String>>.diff(from: kept, to: keptSync).operations.isEmpty)
        }

        @Test
        func `subtree extracts standalone copy of subtree`() throws {
            let tree = try makeGraphParityTree()

            let sub = tree.subtree(at: ["a"])
            #expect(sub != nil)
            #expect(sub!.value == 1)
            #expect(sub!.count == 3)
            #expect(sub!.value(at: ["x"]) == 10)
            #expect(sub!.value(at: ["y"]) == 11)
        }
    }

    extension `Tree.Keyed Tests`.`Edge Case` {

        @Test
        func `read-only subscript returns nil for missing path`() {
            let tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 1)
            let result: Int? = tree[["nonexistent"]]
            #expect(result == nil)
        }

        @Test
        func `sparse subscript set at empty key path creates root`() {
            var tree = __Tree<__TreeColumn.Keyed<Int?, String>>()
            #expect(tree.isEmpty)

            tree[[] as [String]] = 42
            #expect(tree.value == 42)
            #expect(tree.count == 1)
        }

        @Test
        func `sparse insert at empty key path updates existing root`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int?, String>>(rootValue: 1)
            let pos = try tree.insert(Optional(99), at: [] as [String])
            #expect(tree.value == 99)
            #expect(pos == tree.root)
        }

        @Test
        func `subtree returns nil for nonexistent path`() {
            let tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 1)
            #expect(tree.subtree(at: ["missing"]) == nil)
        }

        @Test
        func `children of root returns snapshot safe for mutation`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 0)
            let root = tree.root!
            try tree.insert(1, at: .child(of: root, key: "a"))
            try tree.insert(2, at: .child(of: root, key: "b"))

            let snapshot = tree.children(of: root)!
            #expect(snapshot.count == 2)

            for (_, childPos) in snapshot {
                if let val = tree.peek(at: childPos) {
                    try tree.update(at: childPos, val * 10)
                }
            }

            #expect(tree.value(at: ["a"]) == 10)
            #expect(tree.value(at: ["b"]) == 20)
        }
    }

    extension `Tree.Keyed Tests`.Integration {

        @Test
        func `sparse graph workflow matches Graph usage pattern`() {

            var tree = __Tree<__TreeColumn.Keyed<String?, String>>()

            tree[["suite", "testA"]] = "test A"
            tree[["suite", "testB"]] = "test B"
            tree[["standalone"]] = "standalone"

            #expect(tree[["suite", "testA"]] == "test A")
            #expect(tree[["suite", "testB"]] == "test B")
            #expect(tree[["standalone"]] == "standalone")
            #expect(tree[["suite"]] == nil)

            tree[["suite", "testA"]]?.append(" (modified)")
            #expect(tree[["suite", "testA"]] == "test A (modified)")
        }

        @Test
        func `subtree is independent of source tree mutations`() throws {
            var tree = try makeGraphParityTree()

            let sub = tree.subtree(at: ["a"])!
            #expect(sub.value == 1)
            #expect(sub.value(at: ["x"]) == 10)

            try tree.update(999, at: ["a"])
            try tree.update(888, at: ["a", "x"])

            #expect(sub.value == 1)
            #expect(sub.value(at: ["x"]) == 10)

            #expect(tree.value(at: ["a"]) == 999)
            #expect(tree.value(at: ["a", "x"]) == 888)
        }
    }

    extension `Tree.Keyed Tests`.Unit {

        @Test
        func `P4 Error flows from the column and resolves per instantiation`() {

            let _: __TreeKeyedError<String>.Type = __Tree<__TreeColumn.Keyed<Int, String>>.Error.self

            let keyed: __Tree<__TreeColumn.Keyed<Int, String>>.Error = .keyOccupied("k")
            var matchedKeyOccupied = false
            switch keyed {
            case .invalidPosition, .rootOccupied, .cannotRemoveNonLeaf:
                matchedKeyOccupied = false

            case .keyOccupied(let key):
                matchedKeyOccupied = (key == "k")
            }
            #expect(matchedKeyOccupied)

            #expect(__Tree<__TreeColumn.Keyed<Int, String>>.Error.self == __TreeKeyedError<String>.self)
        }
    }

    extension `Tree.Keyed Tests`.Unit {

        @Test
        func `subtree keeps the source child key order`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(0, at: KeyedInsertPosition.root)
            let a = try tree.insert(1, at: .child(of: root, key: "a"))
            _ = try tree.insert(12, at: .child(of: a, key: "z"))
            _ = try tree.insert(10, at: .child(of: a, key: "x"))
            _ = try tree.insert(11, at: .child(of: a, key: "y"))

            let sub = try #require(tree.subtree(at: ["a"]))
            let subRoot = try #require(sub.root)
            var keys: [String] = []
            var values: [Int] = []
            sub.children(of: subRoot) { key, position in
                keys.append(key)
                if let value = sub.peek(at: position) { values.append(value) }
            }
            #expect(keys == ["z", "x", "y"])
            #expect(values == [12, 10, 11])
        }
    }

    extension `Tree.Keyed Tests`.`Edge Case` {

        @Test
        func `zip with an empty left tree produces empty result`() throws {
            let lhs = __Tree<__TreeColumn.Keyed<Int, String>>()
            var rhs = __Tree<__TreeColumn.Keyed<Int, String>>()
            _ = try rhs.insert(1, at: KeyedInsertPosition.root)

            let zipped = zip(lhs, rhs)
            #expect(zipped.isEmpty)
        }

        @Test
        func `zip of two empty trees is empty`() {
            let lhs = __Tree<__TreeColumn.Keyed<Int, String>>()
            let rhs = __Tree<__TreeColumn.Keyed<Int, String>>()

            let zipped = zip(lhs, rhs)
            #expect(zipped.isEmpty)
        }
    }

    extension `Tree.Keyed Tests`.`Edge Case` {

        private static func deep() throws -> __Tree<__TreeColumn.Keyed<Int, String>> {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 1)
            try tree.insert(2, at: ["a"], intermediateValue: { _ in 0 })
            try tree.insert(3, at: ["a", "b"], intermediateValue: { _ in 0 })
            try tree.insert(4, at: ["a", "b", "c"], intermediateValue: { _ in 0 })
            return tree
        }

        @Test
        func `an insert at the empty key path sets the root`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let made = try tree.insert(1, at: [], intermediateValue: { _ in 0 })
            #expect(tree.root == made)
            #expect(tree.value == 1)
            #expect(try tree.insert(2, at: [], intermediateValue: { _ in 0 }) == made)
            #expect(tree.value == 2)
            #expect(tree.count == 1)
        }

        @Test
        func `a subscript sets the root at the empty key path again`() {
            var tree = __Tree<__TreeColumn.Keyed<Int?, String>>()
            tree[[] as [String]] = 1
            tree[[] as [String]] = 2
            #expect(tree.value == 2)
            #expect(tree.count == 1)
        }

        @Test
        func `an insert of an optional value makes the nodes above it without one`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int?, String>>()
            let made = try tree.insert(Optional(5), at: ["a", "b"])
            #expect(tree.peek(at: made) == 5)
            #expect(tree.count == 3)
            #expect(tree.value == .some(nil))
            #expect(tree.value(at: ["a"]) == .some(nil))
        }

        @Test
        func `an insert keeps what stands on its key path`() throws {
            var tree = try Self.deep()
            try tree.insert(9, at: ["a", "b"], intermediateValue: { _ in 0 })
            try tree.insert(7, at: ["x", "y"], intermediateValue: { $0 == "x" ? 5 : 6 })
            #expect(tree.count == 6)
            #expect(tree.values(along: ["a", "b", "c"]) == [2, 9, 4])
            #expect(tree.values(along: ["x", "y"]) == [5, 7])
        }

        @Test
        func `zip, compactMap and subtree reach below the first children`() throws {
            let tree = try Self.deep()
            #expect(zip(tree, tree).value(at: ["a", "b", "c"]).map { $0.0 + $0.1 } == 8)
            #expect(tree.compactMap { $0 * 10 }.values(along: ["a", "b", "c"]) == [20, 30, 40])
            #expect(tree.subtree(at: ["a"])?.values(along: ["b", "c"]) == [3, 4])
        }

        @Test
        func `prune reaches below the first children and takes each match once`() throws {
            var tree = try Self.deep()
            tree.prune { $0 >= 3 }
            #expect(tree.count == 2)
            #expect(tree.value(at: ["a"]) == 2)
            #expect(tree.value(at: ["a", "b"]) == nil)
        }

        @Test
        func `an empty tree gives empty trees`() {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            #expect(tree.map { $0 }.isEmpty)
            #expect(tree.compactMap { Optional($0) }.isEmpty)
            #expect(tree.compactMap { (_: [String], value: Int) in Optional(value) }.isEmpty)
            tree.prune { _ in true }
            #expect(tree.position(at: []) == nil)
            #expect(tree.subtree(at: []) == nil)
            #expect(tree.isEmpty)
        }

        @Test(.timeLimit(.minutes(1)))
        func `an empty tree calls no asynchronous body`() async {
            let tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            #expect(await tree.compactMap { (_: [String], value: Int) async in Optional(value) }.isEmpty)
            await tree.forEach { (_: [String], _: Int) async in Issue.record("an empty tree has no element") }
        }

        @Test
        func `setting no value leaves the root as it is`() {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 1)
            tree.value = nil
            #expect(tree.value == 1)
        }

        @Test
        func `a position or key path without a node is refused`() throws {
            var tree = try Self.deep()
            let leaf = try #require(tree.position(at: ["a", "b", "c"]))
            #expect(tree.key(of: leaf) == "c")
            #expect(tree.path(to: leaf) == ["a", "b", "c"])
            try tree.remove(at: leaf)

            #expect(tree.key(of: leaf) == nil)
            #expect(tree.path(to: leaf) == nil)
            #expect(tree.children(of: leaf) == nil)
            tree.children(of: leaf) { _, _ in Issue.record("a removed node has no child") }
            #expect(throws: __TreeKeyedError<String>.self) { try tree.update(at: leaf, 5) }
            #expect(throws: __TreeKeyedError<String>.self) { try tree.update(5, at: ["a", "b", "c"]) }
        }

        @Test
        func `the storage of a removed node gives no key and no children`() throws {
            var tree = try Self.deep()
            let leaf = try #require(tree.position(at: ["a", "b", "c"]))
            let handle = try #require(tree._liveHandle(leaf))
            #expect(tree._storage._parentKey(of: handle) == "c")
            try tree.remove(at: leaf)
            #expect(tree._storage._parentKey(of: handle) == nil)
            #expect(tree._storage._children(of: handle).isEmpty)
        }

        @Test(arguments: [
            (__TreeError.slotOccupied, "invalid position"),
            (.invalidPosition, "invalid position"),
            (.childIndexOutOfBounds, "invalid position"),
            (.invalidCapacity, "invalid position"),
            (.rootOccupied, "root position is already occupied"),
            (.cannotRemoveNonLeaf, "cannot remove non-leaf node; use prune instead"),
        ])
        func `an error of the tree keeps its meaning without a key`(_ error: __TreeError, _ text: String) {
            #expect(__Tree<__TreeColumn.Keyed<Int, String>>._map(error).description == text)
        }
    }
#endif
