#if Sequence
    import Index
    import Testing
    import Tree_N

    @Suite
    struct `__TreeColumn.N Tests` {

        @Test
        func `a tree grows past the capacity it was made with`() throws {
            var tree = __Tree<__TreeColumn.N<Int, 2>>(minimumCapacity: 2)
            let root = try tree.insert(1, at: .root)
            let left = try tree.insert(2, at: .left(of: root))
            let right = try tree.insert(3, at: .right(of: root))
            #expect([root, left, right].map { tree.peek(at: $0) } == [1, 2, 3])
        }

        @Test
        func `a tree of elements that cannot be copied grows past its capacity`() throws {
            var tree = __Tree<__TreeColumn.N<Unique, 2>>(minimumCapacity: 1)
            let root = try tree.insert(Unique(value: 1), at: .root)
            let left = try tree.insert(Unique(value: 2), at: .left(of: root))
            #expect(tree.peek(at: root) { $0.value } == 1)
            #expect(tree.peek(at: left) { $0.value } == 2)
        }

        @Test
        func `an element changes in place and a removed one does not`() throws {
            var tree = __Tree<__TreeColumn.N<Unique, 2>>()
            let root = try tree.insert(Unique(value: 1), at: .root)
            let left = try tree.insert(Unique(value: 2), at: .left(of: root))
            tree.modify(at: left) { $0.value += 10 }
            #expect(tree.peek(at: root) { $0.value } == 1)
            #expect(try tree.remove(at: left).value == 12)
            #expect(tree.modify(at: left) { $0.value += 10 } == nil)
        }
    }

    private struct Unique: ~Copyable {
        var value: Int
    }
#endif
