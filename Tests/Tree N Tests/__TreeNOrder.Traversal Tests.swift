#if Sequence
    import Sequence
    import Testing
    import Tree_N

    @Suite
    struct `__TreeNOrder.Traversal Tests` {

        @Test
        func `a traversal can be borrowed again and visits the same order`() {
            let tree = __Tree<__TreeColumn.N<Int, 2>> {
                1
                2
                3
                4
            }
            #expect(Self.visited(tree.order.pre) == [1, 2, 4, 3])
            #expect(Self.visited(tree.order.`in`) == [4, 2, 1, 3])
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
