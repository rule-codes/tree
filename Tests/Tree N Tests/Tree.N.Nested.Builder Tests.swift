#if Sequence
    import Testing
    import Index_Test_Support

    @testable import Tree_N

    @Suite
    struct `Tree.N<2>.Nested.Builder Tests` {
        @Suite struct Unit {}
        @Suite struct `Edge Case` {}
    }

    extension `Tree.N<2>.Nested.Builder Tests` {
        @Suite struct Sparse {}

        @Suite struct `Depth Coverage` {}

        @Suite struct `Static Methods` {}
    }

    private typealias BNode = __Tree<__TreeColumn.N<Int, 2>>.Nested.Node

    extension `Tree.N<2>.Nested.Builder Tests` {
        fileprivate static func preOrder(_ tree: borrowing __Tree<__TreeColumn.N<Int, 2>>) -> [Int] {
            var result: [Int] = []
            tree.forEach.pre { result.append($0) }
            return result
        }

        fileprivate static func inOrder(_ tree: borrowing __Tree<__TreeColumn.N<Int, 2>>) -> [Int] {
            var result: [Int] = []
            tree.forEach.in { result.append($0) }
            return result
        }
    }

    extension `Tree.N<2>.Nested.Builder Tests`.Unit {

        @Test
        func `Single leaf node`() throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(42)
            }
            #expect(tree.count == 1)
            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [42])
        }

        @Test
        func `Root with both children`() throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(2)
                    BNode(3)
                }
            }

            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 2, 3])

            #expect(`Tree.N<2>.Nested.Builder Tests`.inOrder(tree) == [2, 1, 3])
        }

        @Test
        func `Three-level complete tree`() throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(2) {
                        BNode(4)
                        BNode(5)
                    }
                    BNode(3) {
                        BNode(6)
                        BNode(7)
                    }
                }
            }

            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 2, 4, 5, 3, 6, 7])

            #expect(`Tree.N<2>.Nested.Builder Tests`.inOrder(tree) == [4, 2, 5, 1, 6, 3, 7])
        }
    }

    extension `Tree.N<2>.Nested.Builder Tests`.Sparse {

        @Test
        func `Root with left child only`() throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(2)
                }
            }

            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 2])
        }

        @Test
        func `Asymmetric tree - left subtree deeper than right`() throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(2) {
                        BNode(4) {
                            BNode(8)
                        }
                    }
                    BNode(3)
                }
            }

            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 2, 4, 8, 3])
        }

        @Test
        func `Left-skewed tree (linked-list shape)`() throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(2) {
                        BNode(3) {
                            BNode(4)
                        }
                    }
                }
            }
            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 2, 3, 4])
        }
    }

    extension `Tree.N<2>.Nested.Builder Tests`.`Edge Case` {

        @Test
        func `Conditional child include`() throws {
            let include = true
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(2)
                    if include {
                        BNode(3)
                    }
                }
            }
            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 2, 3])
        }

        @Test
        func `Conditional child exclude`() throws {
            let include = false
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(2)
                    if include {
                        BNode(3)
                    }
                }
            }

            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 2])
        }

        @Test
        func `If-else child branch`() throws {
            let condition = true
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    if condition {
                        BNode(10)
                    } else {
                        BNode(20)
                    }
                }
            }
            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 10])
        }
    }

    extension `Tree.N<2>.Nested.Builder Tests`.`Edge Case` {

        @Test(arguments: [(true, [1, 10]), (false, [1, 20])])
        func `only the chosen branch gives a child`(_ first: Bool, _ expected: [Int]) throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    if first {
                        BNode(10)
                    } else {
                        BNode(20)
                    }
                }
            }
            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == expected)
        }

        @Test
        func `an array and an optional give their nodes as children`() throws {
            let pair = [BNode(2), BNode(3)]
            let some: BNode? = BNode(4)
            let none: BNode? = nil
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(5) { pair }
                    none
                    some
                }
            }
            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 5, 2, 3, 4])
        }
    }

    extension `Tree.N<2>.Nested.Builder Tests`.`Depth Coverage` {

        @Test
        func `Depth 4 tree`() throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(1) {
                    BNode(2) {
                        BNode(3) {
                            BNode(4) {
                                BNode(5)
                            }
                        }
                    }
                }
            }
            #expect(tree.count == 5)
            #expect(`Tree.N<2>.Nested.Builder Tests`.preOrder(tree) == [1, 2, 3, 4, 5])
        }

        @Test
        func `Balanced depth-3 with 7 nodes`() throws {
            let tree = try __Tree<__TreeColumn.N<Int, 2>> {
                BNode(4) {
                    BNode(2) {
                        BNode(1)
                        BNode(3)
                    }
                    BNode(6) {
                        BNode(5)
                        BNode(7)
                    }
                }
            }

            #expect(`Tree.N<2>.Nested.Builder Tests`.inOrder(tree) == [1, 2, 3, 4, 5, 6, 7])
        }
    }

    extension `Tree.N<2>.Nested.Builder Tests`.`Static Methods` {

        @Test
        func `buildExpression single Node`() {
            let result = __Tree<__TreeColumn.N<Int, 2>>.Nested.Builder.buildExpression(BNode(42))
            #expect(result.count == 1)
            #expect(result[0].element == 42)
        }

        @Test
        func `buildBlock empty`() {
            let result = __Tree<__TreeColumn.N<Int, 2>>.Nested.Builder.buildBlock()
            #expect(result.isEmpty)
        }

        @Test
        func `buildPartialBlock accumulated and next`() {
            let acc: [BNode] = [BNode(1)]
            let next: [BNode] = [BNode(2)]
            let result = __Tree<__TreeColumn.N<Int, 2>>.Nested.Builder.buildPartialBlock(
                accumulated: acc,
                next: next
            )
            #expect(result.count == 2)
            #expect(result[0].element == 1)
            #expect(result[1].element == 2)
        }

        @Test
        func `buildArray flattens components`() {
            let result = __Tree<__TreeColumn.N<Int, 2>>.Nested.Builder.buildArray([
                [BNode(1)],
                [BNode(2), BNode(3)],
            ])
            #expect(result.count == 3)
        }
    }

    extension `Tree.N<2>.Nested.Builder Tests`.`Edge Case` {

        @Test
        func `no node gives an empty tree`() throws {
            let nodes: [BNode] = []
            let tree = try __Tree<__TreeColumn.N<Int, 2>> { nodes }
            #expect(tree.isEmpty)
        }

        @Test
        func `a second root is refused`() {
            #expect(throws: __TreeError.rootOccupied) {
                try __Tree<__TreeColumn.N<Int, 2>> {
                    BNode(1)
                    BNode(2)
                }
            }
        }

        @Test
        func `a third child is refused at any depth`() {
            #expect(throws: __TreeError.childIndexOutOfBounds) {
                try __Tree<__TreeColumn.N<Int, 2>> {
                    BNode(1) {
                        BNode(2) {
                            BNode(3)
                            BNode(4)
                            BNode(5)
                        }
                    }
                }
            }
        }
    }
#endif
