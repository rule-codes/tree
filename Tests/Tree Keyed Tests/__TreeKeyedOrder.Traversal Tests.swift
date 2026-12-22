#if Dictionary
    import Sequence
    import Testing
    import Tree_Keyed

    @Suite
    struct `__TreeKeyedOrder.Traversal Tests` {

        @Test
        func `a traversal can be borrowed again and visits the same order`() throws {
            var tree = __Tree<__TreeColumn.Keyed<Int, String>>(rootValue: 1)
            try tree.insert(2, at: ["a"], intermediateValue: { _ in 0 })
            try tree.insert(3, at: ["b"], intermediateValue: { _ in 0 })
            try tree.insert(4, at: ["a", "x"], intermediateValue: { _ in 0 })
            #expect(Self.visited(tree.order.pre) == [1, 2, 4, 3])
            #expect(Self.visited(tree.order.post) == [4, 2, 3, 1])
            #expect(Self.visited(tree.order.level) == [1, 2, 3, 4])
        }

        static func visited<Traversal: Iterable>(_ traversal: Traversal) -> [Int]
        where Traversal.Iterator.Element == Int, Traversal.Iterator.Failure == Never {
            var once: [Int] = []
            traversal.forEach { once.append($0) }
            var twice: [Int] = []
            traversal.forEach { twice.append($0) }
            #expect(once == twice)
            return once
        }
    }
#endif
