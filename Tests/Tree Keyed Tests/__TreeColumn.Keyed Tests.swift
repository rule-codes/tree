#if Dictionary
    import Index
    import Testing
    import Tree_Keyed

    @Suite
    struct `__TreeColumn.Keyed Tests` {

        @Test
        func `a tree grows past the capacity it was made with`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>(minimumCapacity: 1)
            tree.value = 1
            try tree.insert(2, at: ["a"], intermediateValue: { _ in 0 })
            try tree.insert(3, at: ["a", "b"], intermediateValue: { _ in 0 })
            #expect(tree.count == 3)
            #expect(tree.value(at: ["a", "b"]) == 3)
        }

        @Test
        func `a tree holds elements that cannot be copied by key`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Unique, String>>()
            let root = try tree.insert(Unique(value: 1), at: .root)
            let child = try tree.insert(Unique(value: 2), at: .child(of: root, at: "a"))
            #expect(tree.peek(at: child) { $0.value } == 2)
            #expect(try tree.remove(at: child).value == 2)
            #expect(tree.count == 1)
        }

        @Test
        func `a tree of elements that cannot be copied grows past its capacity`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Unique, String>>(minimumCapacity: 1)
            let root = try tree.insert(Unique(value: 1), at: .root)
            let child = try tree.insert(Unique(value: 2), at: .child(of: root, at: "a"))
            #expect(tree.peek(at: root) { $0.value } == 1)
            #expect(tree.peek(at: child) { $0.value } == 2)
        }
    }

    private struct Unique: ~Copyable {
        let value: Int
    }
#endif
