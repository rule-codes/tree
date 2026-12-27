#if Sequence
    import Index
    import Testing
    import Tree_N

    @Suite
    struct `__TreeNChildSlot Tests` {

        @Test
        func `an index within the arity is a slot and one past it is none`() {
            #expect(__TreeNChildSlot<3>(2)?.index == 2)
            #expect(__TreeNChildSlot<3>(3) == nil)
            #expect(__TreeNChildSlot<3>(0)?.index == 0)
            #expect(__TreeNChildSlot<3>(Index(Ordinal(.max))) == nil)
        }

        @Test
        func `the named slots of three children lie from left to right`() throws {
            var tree = __Tree<__TreeColumn.N<Int, 3>>()
            let root = try tree.insert(0, at: .root)
            try tree.insert(3, at: .right(of: root))
            try tree.insert(1, at: .left(of: root))
            try tree.insert(2, at: .middle(of: root))
            #expect(Self.levels(tree) == [0, 1, 2, 3])
        }

        @Test
        func `the named slots of four children lie row by row`() throws {
            var tree = __Tree<__TreeColumn.N<Int, 4>>()
            let root = try tree.insert(0, at: .root)
            try tree.insert(4, at: .southeast(of: root))
            try tree.insert(3, at: .southwest(of: root))
            try tree.insert(2, at: .northeast(of: root))
            try tree.insert(1, at: .northwest(of: root))
            #expect(Self.levels(tree) == [0, 1, 2, 3, 4])
        }

        static func levels<let n: Int>(_ tree: __Tree<__TreeColumn.N<Int, n>>) -> [Int] {
            var values: [Int] = []
            tree.forEach.level { values.append($0) }
            return values
        }
    }
#endif
