#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Tree_N

    extension Allocations {
        typealias Binary = __Tree<__TreeColumn.N<Int, 2>>

        typealias Node = __TreeNNested<Int>.Node

        static let binary: Binary = Binary {
            1
            2
            3
        }

        static var binaryRoot: __TreePosition { binary.root! }

        static let capacity = Index<Int>.Count(UInt(8))

        @Test
        func `__Tree.init() of a binary tree`() {
            Self.record("__Tree.init()", expected: 4) { Benchmark.consume(Binary()) }
        }

        @Test
        func `__Tree.init(minimumCapacity:) of a binary tree`() {
            let capacity = Self.capacity
            Self.record("__Tree.init(minimumCapacity: Index::Index<Element>.Count)", expected: 4) {
                Benchmark.consume(Binary(minimumCapacity: capacity))
            }
        }

        @Test
        func `__TreeColumn.N.init()`() {
            Self.record("__TreeColumn.N.init()", expected: 4) { Benchmark.consume(__TreeColumn.N<Int, 2>()) }
        }

        @Test
        func `__TreeColumn.N.init(minimumCapacity:)`() {
            let capacity = Self.capacity
            Self.record("__TreeColumn.N.init(minimumCapacity: Index<Element>.Count)", expected: 4) {
                Benchmark.consume(__TreeColumn.N<Int, 2>(minimumCapacity: capacity))
            }
        }

        @Test
        func `__Tree.init(_:) of a builder`() {
            Self.record("__Tree.init(_:)", expected: 15) {
                Benchmark.consume(
                    Binary {
                        1
                        2
                        3
                    }
                )
            }
        }

        @Test
        func `__Tree.arity`() {
            Self.record("__Tree.arity", expected: 0) { Benchmark.consume(Binary.arity) }
        }

        @Test
        func `__Tree.left(of:)`() {
            let root = Self.binaryRoot
            Self.record("__Tree.left(of:)", expected: 0) { Benchmark.consume(Self.binary.left(of: root)) }
        }

        @Test
        func `__Tree.right(of:)`() {
            let root = Self.binaryRoot
            Self.record("__Tree.right(of:)", expected: 0) { Benchmark.consume(Self.binary.right(of: root)) }
        }

        @Test
        func `__Tree.order`() {
            Self.record("__Tree.order", expected: 0) { Benchmark.consume(Self.binary.order) }
        }

        @Test
        func `Property.Borrow.in(_:)`() {
            Self.record("Property::Property.Borrow.`in`(_:)", expected: 1) {
                var sum = 0
                Self.binary.forEach.in { sum += $0 }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__TreeNChildSlot.description`() {
            Self.record("__TreeNChildSlot.description", expected: 0) {
                Benchmark.consume(__TreeNChildSlot<2>.left.description)
            }
        }

        @Test
        func `__TreeNChildSlot.left`() {
            Self.record("__TreeNChildSlot.left", expected: 0) {
                Benchmark.consume(__TreeNChildSlot<2>.left)
                Benchmark.consume(__TreeNChildSlot<3>.left)
            }
        }

        @Test
        func `__TreeNChildSlot.middle`() {
            Self.record("__TreeNChildSlot.middle", expected: 0) { Benchmark.consume(__TreeNChildSlot<3>.middle) }
        }

        @Test
        func `__TreeNChildSlot.right`() {
            Self.record("__TreeNChildSlot.right", expected: 0) {
                Benchmark.consume(__TreeNChildSlot<2>.right)
                Benchmark.consume(__TreeNChildSlot<3>.right)
            }
        }

        @Test
        func `__TreeNChildSlot.northwest`() {
            Self.record("__TreeNChildSlot.northwest", expected: 0) { Benchmark.consume(__TreeNChildSlot<4>.northwest) }
        }

        @Test
        func `__TreeNChildSlot.northeast`() {
            Self.record("__TreeNChildSlot.northeast", expected: 0) { Benchmark.consume(__TreeNChildSlot<4>.northeast) }
        }

        @Test
        func `__TreeNChildSlot.southwest`() {
            Self.record("__TreeNChildSlot.southwest", expected: 0) { Benchmark.consume(__TreeNChildSlot<4>.southwest) }
        }

        @Test
        func `__TreeNChildSlot.southeast`() {
            Self.record("__TreeNChildSlot.southeast", expected: 0) { Benchmark.consume(__TreeNChildSlot<4>.southeast) }
        }

        @Test
        func `__TreeInsertPosition.left(of:)`() {
            let root = Self.binaryRoot
            Self.record("__TreeInsertPosition.left(of: __TreePosition)", expected: 0) {
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<2>>.left(of: root))
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<3>>.left(of: root))
            }
        }

        @Test
        func `__TreeInsertPosition.middle(of:)`() {
            let root = Self.binaryRoot
            Self.record("__TreeInsertPosition.middle(of:)", expected: 0) {
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<3>>.middle(of: root))
            }
        }

        @Test
        func `__TreeInsertPosition.right(of:)`() {
            let root = Self.binaryRoot
            Self.record("__TreeInsertPosition.right(of: __TreePosition)", expected: 0) {
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<2>>.right(of: root))
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<3>>.right(of: root))
            }
        }

        @Test
        func `__TreeInsertPosition.northwest(of:)`() {
            let root = Self.binaryRoot
            Self.record("__TreeInsertPosition.northwest(of:)", expected: 0) {
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<4>>.northwest(of: root))
            }
        }

        @Test
        func `__TreeInsertPosition.northeast(of:)`() {
            let root = Self.binaryRoot
            Self.record("__TreeInsertPosition.northeast(of:)", expected: 0) {
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<4>>.northeast(of: root))
            }
        }

        @Test
        func `__TreeInsertPosition.southwest(of:)`() {
            let root = Self.binaryRoot
            Self.record("__TreeInsertPosition.southwest(of:)", expected: 0) {
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<4>>.southwest(of: root))
            }
        }

        @Test
        func `__TreeInsertPosition.southeast(of:)`() {
            let root = Self.binaryRoot
            Self.record("__TreeInsertPosition.southeast(of:)", expected: 0) {
                Benchmark.consume(__TreeInsertPosition<__TreeNChildSlot<4>>.southeast(of: root))
            }
        }

        @Test
        func `__TreeNOrder.Traversal.pre`() {
            Self.record("__TreeNOrder.Traversal.pre", expected: 0) { Benchmark.consume(Self.binary.order.pre) }
        }

        @Test
        func `__TreeNOrder.Traversal.post`() {
            Self.record("__TreeNOrder.Traversal.post", expected: 0) { Benchmark.consume(Self.binary.order.post) }
        }

        @Test
        func `__TreeNOrder.Traversal.level`() {
            Self.record("__TreeNOrder.Traversal.level", expected: 0) { Benchmark.consume(Self.binary.order.level) }
        }

        @Test
        func `__TreeNOrder.Traversal.in`() {
            Self.record("__TreeNOrder.Traversal.`in`", expected: 0) { Benchmark.consume(Self.binary.order.in) }
        }

        @Test
        func `__TreeNOrder.Pre.Sequence.makeIterator()`() {
            Self.record("__TreeNOrder.Pre.Sequence.makeIterator()", expected: 3) {
                var iterator: __TreeNOrder.Pre.Iterator<__TreeColumn.N<Int, 2>> = Self.binary.order.pre.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `__TreeNOrder.Pre.Iterator.next()`() {
            Self.record("__TreeNOrder.Pre.Iterator.next()", expected: 3) {
                var iterator: __TreeNOrder.Pre.Iterator<__TreeColumn.N<Int, 2>> = Self.binary.order.pre.makeIterator()
                var sum = 0
                while let value = iterator.next() { sum += value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__TreeNOrder.Pre.Sequence.iterableMakeIterator()`() {
            Self.record("__TreeNOrder.Pre.Sequence.iterableMakeIterator()", expected: 4) {
                let sequence = Self.binary.order.pre
                var iterator = sequence.iterableMakeIterator()
                Benchmark.consume(iterator.next(maximumCount: Cardinal(UInt(1))).count)
            }
        }

        @Test
        func `__TreeNOrder.Post.Sequence.makeIterator()`() {
            Self.record("__TreeNOrder.Post.Sequence.makeIterator()", expected: 4) {
                var iterator: __TreeNOrder.Post.Iterator<__TreeColumn.N<Int, 2>> = Self.binary.order.post.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `__TreeNOrder.Post.Iterator.next()`() {
            Self.record("__TreeNOrder.Post.Iterator.next()", expected: 4) {
                var iterator: __TreeNOrder.Post.Iterator<__TreeColumn.N<Int, 2>> = Self.binary.order.post.makeIterator()
                var sum = 0
                while let value = iterator.next() { sum += value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__TreeNOrder.Post.Sequence.iterableMakeIterator()`() {
            Self.record("__TreeNOrder.Post.Sequence.iterableMakeIterator()", expected: 5) {
                let sequence = Self.binary.order.post
                var iterator = sequence.iterableMakeIterator()
                Benchmark.consume(iterator.next(maximumCount: Cardinal(UInt(1))).count)
            }
        }

        @Test
        func `__TreeNOrder.Level.Sequence.makeIterator()`() {
            Self.record("__TreeNOrder.Level.Sequence.makeIterator()", expected: 7) {
                var iterator: __TreeNOrder.Level.Iterator<__TreeColumn.N<Int, 2>> = Self.binary.order.level.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `__TreeNOrder.Level.Iterator.next()`() {
            Self.record("__TreeNOrder.Level.Iterator.next()", expected: 7) {
                var iterator: __TreeNOrder.Level.Iterator<__TreeColumn.N<Int, 2>> = Self.binary.order.level.makeIterator()
                var sum = 0
                while let value = iterator.next() { sum += value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__TreeNOrder.Level.Sequence.iterableMakeIterator()`() {
            Self.record("__TreeNOrder.Level.Sequence.iterableMakeIterator()", expected: 8) {
                let sequence = Self.binary.order.level
                var iterator = sequence.iterableMakeIterator()
                Benchmark.consume(iterator.next(maximumCount: Cardinal(UInt(1))).count)
            }
        }

        @Test
        func `__TreeNOrder.In.Sequence.makeIterator()`() {
            Self.record("__TreeNOrder.In.Sequence.makeIterator()", expected: 1) {
                var iterator: __TreeNOrder.In.Iterator<__TreeColumn.N<Int, 2>> = Self.binary.order.in.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `__TreeNOrder.In.Iterator.next()`() {
            Self.record("__TreeNOrder.In.Iterator.next()", expected: 1) {
                var iterator: __TreeNOrder.In.Iterator<__TreeColumn.N<Int, 2>> = Self.binary.order.in.makeIterator()
                var sum = 0
                while let value = iterator.next() { sum += value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__TreeNOrder.In.Sequence.iterableMakeIterator()`() {
            Self.record("__TreeNOrder.In.Sequence.iterableMakeIterator()", expected: 2) {
                let sequence = Self.binary.order.in
                var iterator = sequence.iterableMakeIterator()
                Benchmark.consume(iterator.next(maximumCount: Cardinal(UInt(1))).count)
            }
        }

        @Test
        func `__TreeNNested.Node.init(_:)`() {
            Self.record("__TreeNNested.Node.init(_:)", expected: 0) { Benchmark.consume(Node(1)) }
        }

        @Test
        func `__TreeNNested.Node.init(_:_:)`() {
            Self.record("__TreeNNested.Node.init(_:_:)", expected: 1) {
                Benchmark.consume(
                    Node(1) {
                        Node(2)
                        Node(3)
                    }
                )
            }
        }

        @Test
        func `__TreeNNested.Builder.buildExpression(_:) of a node`() {
            let node = Node(1)
            Self.record("__TreeNNested.Builder.buildExpression(_: Node)", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildExpression(node))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildExpression(_:) of nodes`() {
            let nodes = [Node(2)]
            Self.record("__TreeNNested.Builder.buildExpression(_: [Node])", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildExpression(nodes))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildExpression(_:) of an optional node`() {
            let node = Node(1)
            Self.record("__TreeNNested.Builder.buildExpression(_: Node?)", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildExpression(Optional(node)))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildBlock()`() {
            Self.record("__TreeNNested.Builder.buildBlock()", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildBlock())
            }
        }

        @Test
        func `__TreeNNested.Builder.buildPartialBlock(first:)`() {
            let nodes = [Node(1)]
            Self.record("__TreeNNested.Builder.buildPartialBlock(first: [Node])", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildPartialBlock(first: nodes))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildPartialBlock(first:) of void`() {
            Self.record("__TreeNNested.Builder.buildPartialBlock(first: Void)", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildPartialBlock(first: ()))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildPartialBlock(accumulated:next:)`() {
            let first = [Node(1)]
            let next = [Node(2)]
            Self.record("__TreeNNested.Builder.buildPartialBlock(accumulated:next:)", expected: 1) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildPartialBlock(accumulated: first, next: next))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildOptional(_:)`() {
            let nodes: [Node]? = [Node(1)]
            Self.record("__TreeNNested.Builder.buildOptional(_:)", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildOptional(nodes))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildEither(first:)`() {
            let nodes = [Node(1)]
            Self.record("__TreeNNested.Builder.buildEither(first:)", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildEither(first: nodes))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildEither(second:)`() {
            let nodes = [Node(1)]
            Self.record("__TreeNNested.Builder.buildEither(second:)", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildEither(second: nodes))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildArray(_:)`() {
            let components = [[Node(1)], [Node(2)]]
            Self.record("__TreeNNested.Builder.buildArray(_:)", expected: 2) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildArray(components))
            }
        }

        @Test
        func `__TreeNNested.Builder.buildLimitedAvailability(_:)`() {
            let nodes = [Node(1)]
            Self.record("__TreeNNested.Builder.buildLimitedAvailability(_:)", expected: 0) {
                Benchmark.consume(__TreeNNested<Int>.Builder.buildLimitedAvailability(nodes))
            }
        }
    }
#endif
