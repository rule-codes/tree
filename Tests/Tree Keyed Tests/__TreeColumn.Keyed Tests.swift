#if Dictionary
    import Index
    import Testing
    import Tree_Keyed

    @Suite
    struct `__TreeColumn.Keyed Tests` {

        @Test
        func `a tree grows past the capacity it was made with`() throws {
            var tree = try __Tree<__TreeColumn.Keyed<Int, String>>(minimumCapacity: 1)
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
            var tree = try __Tree<__TreeColumn.Keyed<Unique, String>>(minimumCapacity: 1)
            let root = try tree.insert(Unique(value: 1), at: .root)
            let child = try tree.insert(Unique(value: 2), at: .child(of: root, at: "a"))
            #expect(tree.peek(at: root) { $0.value } == 1)
            #expect(tree.peek(at: child) { $0.value } == 2)
        }

        @Test
        func `the handle of a removed node gives nothing and links nothing`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let root = try tree.insert(1, at: __TreeInsertPosition.root)
            let child = try tree.insert(2, at: __TreeInsertPosition.child(of: root, at: "a"))
            let parent = try #require(tree._liveHandle(root))
            let handle = try #require(tree._liveHandle(child))
            #expect(tree._storage._childHandle(at: parent, address: "a") == handle)
            #expect(tree._storage._childHandle(at: handle, address: "a") == nil)
            try tree.remove(at: child)

            #expect(tree._storage._childHandle(at: parent, address: "a") == nil)
            #expect(tree._storage._childHandle(at: handle, address: "a") == nil)
            #expect(tree._childCount(at: handle) == nil)
            #expect(tree._storage._parentHandle(of: handle) == nil)
            #expect(tree._storage._withElementMut(at: handle) { $0 += 1 } == nil)
            #expect(tree._storage._removeNode(handle) == nil)
            #expect(throws: __TreeError.invalidPosition) { try tree._storage._validateLink(to: handle, at: "a") }
            let linked = tree._storage._linkChild(handle, to: parent, at: "a")
            #expect(!linked)
            let adopted = tree._storage._linkChild(parent, to: handle, at: "a")
            #expect(!adopted)
            tree._storage._unlinkChild(handle, from: parent)
            tree._forEachChild(at: handle) { _ in Issue.record("a removed node has no child") }
            #expect(tree._childCount(at: parent) == 0)
            #expect(tree.count == 1)
        }

        @Test
        func `linking says so and gives the child its place`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>()
            let position = try tree.insert(1, at: __TreeInsertPosition.root)
            let root = try #require(tree._liveHandle(position))
            let child = tree._storage._insertNode(2, parent: root)
            let linked = tree._storage._linkChild(child, to: root, at: "a")
            #expect(linked)
            #expect(tree._storage._childHandle(at: root, address: "a") == child)
            tree._storage._unlinkChild(root, from: child)
            #expect(tree._childCount(at: root) == 1)
        }

        @Test
        func `a capacity that does not fit in the address space is refused`() {
            #expect(throws: __TreeError.invalidCapacity) {
                _ = try __Tree<__TreeColumn.Keyed<Int, String>>(minimumCapacity: .init(.max)).count
            }
            #expect(throws: __TreeError.invalidCapacity) {
                _ = try __Tree<__TreeColumn.Keyed<Unique, String>>(minimumCapacity: .init(.max)).count
            }
        }
    }

    private struct Unique: ~Copyable {
        let value: Int
    }
#endif
