#if Sequence
    import Index
    import Testing
    import Tree_N

    @Suite
    struct `__TreeColumn.N Tests` {

        @Test
        func `a tree grows past the capacity it was made with`() throws {
            var tree = try __Tree<__TreeColumn.N<Int, 2>>(minimumCapacity: 2)
            let root = try tree.insert(1, at: .root)
            let left = try tree.insert(2, at: .left(of: root))
            let right = try tree.insert(3, at: .right(of: root))
            #expect([root, left, right].map { tree.peek(at: $0) } == [1, 2, 3])
        }

        @Test
        func `a tree of elements that cannot be copied grows past its capacity`() throws {
            var tree = try __Tree<__TreeColumn.N<Unique, 2>>(minimumCapacity: 1)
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

        @Test
        func `the handle of a removed node gives nothing and links nothing`() throws {
            var tree = __Tree<__TreeColumn.N<Int, 2>>()
            let root = try tree.insert(1, at: __TreeInsertPosition.root)
            let child = try tree.insert(2, at: __TreeInsertPosition.child(of: root, at: .left))
            let parent = try #require(tree._liveHandle(root))
            let handle = try #require(tree._liveHandle(child))
            #expect(tree._storage._childHandle(at: parent, address: .left) == handle)
            #expect(tree._storage._childHandle(at: handle, address: .left) == nil)
            try tree.remove(at: child)

            #expect(tree._storage._childHandle(at: parent, address: .left) == nil)
            #expect(tree._storage._childHandle(at: handle, address: .left) == nil)
            #expect(tree._childCount(at: handle) == nil)
            #expect(tree._storage._parentHandle(of: handle) == nil)
            #expect(tree._storage._withElementMut(at: handle) { $0 += 1 } == nil)
            #expect(tree._storage._removeNode(handle) == nil)
            #expect(throws: __TreeError.invalidPosition) { try tree._storage._validateLink(to: handle, at: .left) }
            let linked = tree._storage._linkChild(handle, to: parent, at: .left)
            #expect(!linked)
            let adopted = tree._storage._linkChild(parent, to: handle, at: .left)
            #expect(!adopted)
            tree._storage._unlinkChild(handle, from: parent)
            tree._forEachChild(at: handle) { _ in Issue.record("a removed node has no child") }
            #expect(tree._childCount(at: parent) == 0)
            #expect(tree.count == 1)
        }

        @Test
        func `linking says so and gives the child its place`() throws {
            var tree = __Tree<__TreeColumn.N<Int, 2>>()
            let position = try tree.insert(1, at: __TreeInsertPosition.root)
            let root = try #require(tree._liveHandle(position))
            let child = tree._storage._insertNode(2, parent: root)
            let linked = tree._storage._linkChild(child, to: root, at: .left)
            #expect(linked)
            #expect(tree._storage._childHandle(at: root, address: .left) == child)
            tree._storage._unlinkChild(root, from: child)
            #expect(tree._childCount(at: root) == 1)
        }

        @Test
        func `a capacity that does not fit in the address space is refused`() {
            #expect(throws: __TreeError.invalidCapacity) {
                _ = try __Tree<__TreeColumn.N<Int, 2>>(minimumCapacity: .init(.max)).count
            }
            #expect(throws: __TreeError.invalidCapacity) {
                _ = try __Tree<__TreeColumn.N<Unique, 2>>(minimumCapacity: .init(.max)).count
            }
        }
    }

    private struct Unique: ~Copyable {
        var value: Int
    }
#endif
