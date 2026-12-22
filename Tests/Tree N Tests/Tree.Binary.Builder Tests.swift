#if Sequence
    import Testing
    import Index_Test_Support

    @testable import Tree_N

    @Suite
    struct `Tree.Binary.Builder Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
        @Suite struct Integration {}
    }

    extension `Tree.Binary.Builder Tests` {
        @Suite struct `Level Order` {}

        @Suite struct `Static Methods` {}
    }

    extension `Tree.Binary.Builder Tests` {

        fileprivate static func inOrder(
            _ tree: borrowing __Tree<__TreeColumn.N<Int, 2>>
        ) -> [Int] {
            var result: [Int] = []
            tree.forEach.in { result.append($0) }
            return result
        }

        fileprivate static func preOrder(
            _ tree: borrowing __Tree<__TreeColumn.N<Int, 2>>
        ) -> [Int] {
            var result: [Int] = []
            tree.forEach.pre { result.append($0) }
            return result
        }
    }

    extension `Tree.Binary.Builder Tests`.`Level Order` {

        @Test
        func `Single element makes root`() {
            let tree = __Tree<__TreeColumn.N<Int, 2>> { 1 }
            #expect(tree.count == 1)
        }

        @Test
        func `Three elements form root with two children`() {
            let tree = __Tree<__TreeColumn.N<Int, 2>> {
                1
                2
                3
            }

            #expect(`Tree.Binary.Builder Tests`.inOrder(tree) == [2, 1, 3])

            #expect(`Tree.Binary.Builder Tests`.preOrder(tree) == [1, 2, 3])
        }

        @Test
        func `Seven elements form complete tree`() {

            let tree = __Tree<__TreeColumn.N<Int, 2>> {
                1
                2
                3
                4
                5
                6
                7
            }

            #expect(`Tree.Binary.Builder Tests`.inOrder(tree) == [4, 2, 5, 1, 6, 3, 7])

            #expect(`Tree.Binary.Builder Tests`.preOrder(tree) == [1, 2, 4, 5, 3, 6, 7])
        }
    }

    extension `Tree.Binary.Builder Tests`.Unit {

        @Test
        func `Empty block produces empty tree`() {
            let tree = __Tree<__TreeColumn.N<Int, 2>> {}
            #expect(tree.isEmpty)
        }

        @Test
        func `Optional element - some`() {
            let value: Int? = 42
            let tree = __Tree<__TreeColumn.N<Int, 2>> { value }
            #expect(tree.count == 1)
        }

        @Test
        func `Optional element - none produces empty tree`() {
            let value: Int? = nil
            let tree = __Tree<__TreeColumn.N<Int, 2>> { value }
            #expect(tree.isEmpty)
        }

        @Test
        func `Two elements - root with left child only`() {
            let tree = __Tree<__TreeColumn.N<Int, 2>> {
                10
                20
            }
            #expect(tree.count == 2)

            #expect(`Tree.Binary.Builder Tests`.preOrder(tree) == [10, 20])
        }
    }

    extension `Tree.Binary.Builder Tests`.Unit {

        @Test
        func `Conditional include adds to layout`() {
            let include = true
            let tree = __Tree<__TreeColumn.N<Int, 2>> {
                1
                2
                if include {
                    3
                }
            }
            #expect(tree.count == 3)
        }

        @Test
        func `Conditional exclude reduces layout`() {
            let include = false
            let tree = __Tree<__TreeColumn.N<Int, 2>> {
                1
                2
                if include {
                    3
                }
            }
            #expect(tree.count == 2)
        }

        @Test
        func `For loop builds wide tree`() {
            @__Tree<__TreeColumn.N<Int, 2>>.Builder
            func elements() -> [Int] {
                for i in 1...7 {
                    i
                }
            }
            let tree = __Tree<__TreeColumn.N<Int, 2>>(elements)
            #expect(tree.count == 7)
        }
    }

    extension `Tree.Binary.Builder Tests`.`Edge Case` {

        @Test
        func `Many elements`() {
            @__Tree<__TreeColumn.N<Int, 2>>.Builder
            func elements() -> [Int] {
                for i in 0..<31 {
                    i
                }
            }
            let tree = __Tree<__TreeColumn.N<Int, 2>>(elements)
            #expect(tree.count == 31)
        }

        @Test
        func `Mixed with Optional none entries`() {
            let none: Int? = nil
            let some: Int? = 99
            let tree = __Tree<__TreeColumn.N<Int, 2>> {
                1
                none
                some
            }

            #expect(tree.count == 2)
        }
    }

    extension `Tree.Binary.Builder Tests`.`Edge Case` {

        @Test(arguments: [(true, [1, 2, 7, 8]), (false, [1, 3, 7, 8])])
        func `the chosen branch and a sequence give their elements in order`(_ first: Bool, _ expected: [Int]) {
            let tree = __Tree<__TreeColumn.N<Int, 2>> {
                1
                if first {
                    2
                } else {
                    3
                }
                7..<9
            }
            var values: [Int] = []
            tree.forEach.level { values.append($0) }
            #expect(values == expected)
        }
    }

    extension `Tree.Binary.Builder Tests`.Integration {

        @Test
        func `Builder result accepts further inserts via imperative API`() throws {
            var tree = __Tree<__TreeColumn.N<Int, 2>> {
                1
                2
                3
            }

            let root = tree.root!
            let leftOfRoot = tree.child.at(.left, of: root)!
            try tree.insert(99, at: .left(of: leftOfRoot))
            #expect(tree.count == 4)
        }
    }

    extension `Tree.Binary.Builder Tests`.`Static Methods` {

        @Test
        func `buildExpression single element`() {
            let result = __Tree<__TreeColumn.N<Int, 2>>.Builder.buildExpression(42)
            #expect(result == [42])
        }

        @Test
        func `buildExpression array`() {
            let result = __Tree<__TreeColumn.N<Int, 2>>.Builder.buildExpression([1, 2, 3])
            #expect(result == [1, 2, 3])
        }

        @Test
        func `buildPartialBlock accumulated`() {
            let result = __Tree<__TreeColumn.N<Int, 2>>.Builder.buildPartialBlock(
                accumulated: [1, 2],
                next: [3, 4]
            )
            #expect(result == [1, 2, 3, 4])
        }

        @Test
        func `buildArray flattens components`() {
            let result = __Tree<__TreeColumn.N<Int, 2>>.Builder.buildArray([[1, 2], [3]])
            #expect(result == [1, 2, 3])
        }
    }
#endif
