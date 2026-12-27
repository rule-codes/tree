#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Tree_Keyed

    extension Allocations {
        typealias Keyed = __Tree<__TreeColumn.Keyed<Int, Int>>

        typealias Optionals = __Tree<__TreeColumn.Keyed<Int?, Int>>

        static let keyed: Keyed = {
            var tree = Keyed()
            do {
                let root = try tree.insert(1, at: Keyed.Insert.Position.root)
                _ = try tree.insert(2, at: Keyed.Insert.Position.child(of: root, key: 10))
                _ = try tree.insert(3, at: Keyed.Insert.Position.child(of: root, key: 20))
            } catch {}
            return tree
        }()

        static let optionals: Optionals = {
            var tree = Optionals()
            do { _ = try tree.insert(1, at: Optionals.Insert.Position.root) } catch {}
            return tree
        }()

        static var keyedRoot: __TreePosition { keyed.root! }

        static var keyedChild: __TreePosition { keyed.position(at: [10])! }

        static let capacity = Index<Int>.Count(UInt(8))

        @Test
        func `__Tree.init() of a keyed tree`() {
            Self.record("__Tree.init()", expected: 4) { Benchmark.consume(Keyed()) }
        }

        @Test
        func `__Tree.init(minimumCapacity:) of a keyed tree`() {
            let capacity = Self.capacity
            Self.record("__Tree.init(minimumCapacity: Index::Index<Element>.Count)", expected: 4) {
                do { Benchmark.consume(try Keyed(minimumCapacity: capacity)) } catch {}
            }
        }

        @Test
        func `__Tree.init(rootValue:)`() {
            Self.record("__Tree.init(rootValue:)", expected: 8) { Benchmark.consume(Keyed(rootValue: 1)) }
        }

        @Test
        func `__TreeColumn.Keyed.init()`() {
            Self.record("__TreeColumn.Keyed.init()", expected: 4) {
                Benchmark.consume(__TreeColumn.Keyed<Int, Int>())
            }
        }

        @Test
        func `__TreeColumn.Keyed.init() of hashable keys`() {
            Self.record("__TreeColumn.Keyed.init() where Key: Hashable", expected: 4) {
                Benchmark.consume(__TreeColumn.Keyed<Int, Int>())
            }
        }

        @Test
        func `__TreeColumn.Keyed.init(minimumCapacity:)`() {
            let capacity = Self.capacity
            Self.record("__TreeColumn.Keyed.init(minimumCapacity: Index<Element>.Count)", expected: 4) {
                do { Benchmark.consume(try __TreeColumn.Keyed<Int, Int>(minimumCapacity: capacity)) } catch {}
            }
        }

        @Test
        func `__Tree.key(of:)`() {
            let child = Self.keyedChild
            Self.record("__Tree.key(of:)", expected: 0) { Benchmark.consume(Self.keyed.key(of: child)) }
        }

        @Test
        func `__Tree.children(of:)`() {
            let root = Self.keyedRoot
            Self.record("__Tree.children(of:)", expected: 4) { Benchmark.consume(Self.keyed.children(of: root)) }
        }

        @Test
        func `__Tree.children(of:_:)`() {
            let root = Self.keyedRoot
            Self.record("__Tree.children(of:_:)", expected: 2) {
                var sum = 0
                Self.keyed.children(of: root) { key, _ in sum += key }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__Tree.path(to:)`() {
            let child = Self.keyedChild
            Self.record("__Tree.path(to:)", expected: 1) { Benchmark.consume(Self.keyed.path(to: child)) }
        }

        @Test
        func `__Tree.position(at:)`() {
            let path = [10]
            Self.record("__Tree.position(at:)", expected: 0) { Benchmark.consume(Self.keyed.position(at: path)) }
        }

        @Test
        func `__Tree.value(at:)`() {
            let path = [10]
            Self.record("__Tree.value(at:)", expected: 0) { Benchmark.consume(Self.keyed.value(at: path)) }
        }

        @Test
        func `__Tree.values(along:)`() {
            let path = [10]
            Self.record("__Tree.values(along:)", expected: 1) { Benchmark.consume(Self.keyed.values(along: path)) }
        }

        @Test
        func `__Tree.value`() {
            Self.record("__Tree.value", expected: 0) { Benchmark.consume(Self.keyed.value) }
        }

        @Test
        func `__Tree.subscript(_: [Key])`() {
            let path = [10]
            Self.record("__Tree.subscript(_: [Key])", expected: 0) { Benchmark.consume(Self.keyed[path]) }
        }

        @Test
        func `__Tree.subscript(_: Key)`() {
            Self.record("__Tree.subscript(_: Key)", expected: 0) { Benchmark.consume(Self.keyed[10]) }
        }

        @Test
        func `__Tree.update(at:_:)`() {
            let child = Self.keyedChild
            Self.record("__Tree.update(at:_:)", expected: 5) {
                var tree = Self.keyed
                do { try tree.update(at: child, 5) } catch {}
                Benchmark.consume(tree)
            }
        }

        @Test
        func `__Tree.update(_:at:)`() {
            let path = [10]
            Self.record("__Tree.update(_:at:)", expected: 5) {
                var tree = Self.keyed
                do { try tree.update(5, at: path) } catch {}
                Benchmark.consume(tree)
            }
        }

        @Test
        func `__Tree.insert(_:at:) of an insert position`() {
            let root = Self.keyedRoot
            Self.record("__Tree.insert(_: Value, at: Insert.Position)", expected: 28) {
                var tree = Self.keyed
                do { Benchmark.consume(try tree.insert(4, at: Keyed.Insert.Position.child(of: root, key: 30))) } catch {}
            }
        }

        @Test
        func `__Tree.insert(_:at:) of a key path`() {
            let path = [10, 30]
            Self.record("__Tree.insert(_: U?, at: [Key])", expected: 28) {
                var tree = Self.optionals
                do { Benchmark.consume(try tree.insert(4, at: path)) } catch {}
            }
        }

        @Test
        func `__Tree.insert(_:at:intermediateValue:)`() {
            let path = [10, 30]
            Self.record("__Tree.insert(_:at:intermediateValue:)", expected: 15) {
                var tree = Self.keyed
                do { Benchmark.consume(try tree.insert(4, at: path) { _ in 0 }) } catch {}
            }
        }

        @Test
        func `__Tree.subtree(at:)`() {
            let path = [10]
            Self.record("__Tree.subtree(at:)", expected: 9) { Benchmark.consume(Self.keyed.subtree(at: path)) }
        }

        @Test
        func `__Tree.prune(where:)`() {
            Self.record("__Tree.prune(where:)", expected: 17) {
                var tree = Self.keyed
                tree.prune { $0 == 2 }
                Benchmark.consume(tree)
            }
        }

        @Test
        func `__Tree.forEach(_:)`() {
            Self.record("__Tree.forEach(_: ([Key], Value) throws(E) -> Void)", expected: 5) {
                var sum = 0
                Self.keyed.forEach { path, value in sum += path.count + value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__Tree.forEach(_:) with an async body`() {
            Self.record("__Tree.forEach(_: ([Key], Value) async throws(E) -> Void)", expected: 5) { () async in
                var sum = 0
                await Self.keyed.forEach { path, value async in sum += path.count + value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__Tree.map(_:) of a value`() {
            Self.record("__Tree.map(_: (Value) -> U)", expected: 28) {
                Benchmark.consume(Self.keyed.map { $0 * 2 })
            }
        }

        @Test
        func `__Tree.map(_:) of a path and a value`() {
            Self.record("__Tree.map(_: ([Key], Value) throws(E) -> U)", expected: 30) {
                Benchmark.consume(Self.keyed.map { path, value in path.count + value })
            }
        }

        @Test
        func `__Tree.map(_:) with a recursion flag`() {
            Self.record("__Tree.map(_: ([Key], Value) throws(E) -> (U, recursivelyApply: Bool))", expected: 30) {
                Benchmark.consume(Self.keyed.map { path, value in (path.count + value, recursivelyApply: false) })
            }
        }

        @Test
        func `__Tree.map(_:) with an async transform`() {
            Self.record("__Tree.map(_: ([Key], Value) async throws(E) -> U)", expected: 30) { () async in
                Benchmark.consume(await Self.keyed.map { path, value async in path.count + value })
            }
        }

        @Test
        func `__Tree.map(_:) with an async transform and a recursion flag`() {
            Self.record(
                "__Tree.map(_: ([Key], Value) async throws(E) -> (U, recursivelyApply: Bool))",
                expected: 30
            ) { () async in
                Benchmark.consume(
                    await Self.keyed.map { path, value async in (path.count + value, recursivelyApply: false) }
                )
            }
        }

        @Test
        func `__Tree.compactMap(_:) of a value`() {
            Self.record("__Tree.compactMap(_: (Value) -> U?)", expected: 21) {
                Benchmark.consume(Self.keyed.compactMap { $0 == 2 ? nil : $0 })
            }
        }

        @Test
        func `__Tree.compactMap(_:) of a path and a value`() {
            Self.record("__Tree.compactMap(_: ([Key], Value) throws(E) -> U?)", expected: 14) {
                Benchmark.consume(Self.keyed.compactMap { path, value in path.isEmpty ? value : nil })
            }
        }

        @Test
        func `__Tree.compactMap(_:) with a recursion flag`() {
            Self.record("__Tree.compactMap(_: ([Key], Value) throws(E) -> (U, recursivelyApply: Bool)?)", expected: 13) {
                Benchmark.consume(
                    Self.keyed.compactMap { path, value in
                        path.isEmpty ? (value, recursivelyApply: false) : nil
                    }
                )
            }
        }

        @Test
        func `__Tree.compactMap(_:) with an async transform`() {
            Self.record("__Tree.compactMap(_: ([Key], Value) async throws(E) -> U?)", expected: 13) { () async in
                Benchmark.consume(await Self.keyed.compactMap { path, value async in path.isEmpty ? value : nil })
            }
        }

        @Test
        func `__Tree.compactMap(_:) with an async transform and a recursion flag`() {
            Self.record(
                "__Tree.compactMap(_: ([Key], Value) async throws(E) -> (U, recursivelyApply: Bool)?)",
                expected: 13
            ) { () async in
                Benchmark.consume(
                    await Self.keyed.compactMap { path, value async in
                        path.isEmpty ? (value, recursivelyApply: false) : nil
                    }
                )
            }
        }

        @Test
        func `__Tree.diff(from:to:)`() {
            let changed = Self.keyed.map { $0 + 1 }
            Self.record("__Tree.diff(from:to:)", expected: 29) {
                Benchmark.consume(Keyed.diff(from: Self.keyed, to: changed))
            }
        }

        @Test
        func `__TreeKeyedDiff.isEmpty`() {
            let diff = Keyed.diff(from: Self.keyed, to: Self.keyed)
            Self.record("__TreeKeyedDiff.isEmpty", expected: 0) { Benchmark.consume(diff.isEmpty) }
        }

        @Test
        func `__TreeKeyedError.description`() {
            let error = __TreeKeyedError<Int>.keyOccupied(10)
            Self.record("__TreeKeyedError.description", expected: 1) { Benchmark.consume(error.description) }
        }

        @Test
        func `zip(_:_:) of two keyed trees`() {
            Self.record("zip(_:_:)", expected: 28) { Benchmark.consume(zip(Self.keyed, Self.keyed)) }
        }

        @Test
        func `__Tree.order of a keyed tree`() {
            Self.record("__Tree.order", expected: 0) { Benchmark.consume(Self.keyed.order) }
        }

        @Test
        func `__TreeKeyedOrder.Traversal.pre`() {
            Self.record("__TreeKeyedOrder.Traversal.pre", expected: 0) { Benchmark.consume(Self.keyed.order.pre) }
        }

        @Test
        func `__TreeKeyedOrder.Traversal.post`() {
            Self.record("__TreeKeyedOrder.Traversal.post", expected: 0) { Benchmark.consume(Self.keyed.order.post) }
        }

        @Test
        func `__TreeKeyedOrder.Traversal.level`() {
            Self.record("__TreeKeyedOrder.Traversal.level", expected: 0) { Benchmark.consume(Self.keyed.order.level) }
        }

        @Test
        func `__TreeKeyedOrder.Pre.Sequence.makeIterator()`() {
            Self.record("__TreeKeyedOrder.Pre.Sequence.makeIterator()", expected: 3) {
                var iterator: __TreeKeyedOrder.Pre.Iterator<__TreeColumn.Keyed<Int, Int>> = Self.keyed.order.pre.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `__TreeKeyedOrder.Pre.Iterator.next()`() {
            Self.record("__TreeKeyedOrder.Pre.Iterator.next()", expected: 3) {
                var iterator: __TreeKeyedOrder.Pre.Iterator<__TreeColumn.Keyed<Int, Int>> = Self.keyed.order.pre.makeIterator()
                var sum = 0
                while let value = iterator.next() { sum += value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__TreeKeyedOrder.Pre.Sequence.iterableMakeIterator()`() {
            Self.record("__TreeKeyedOrder.Pre.Sequence.iterableMakeIterator()", expected: 4) {
                let sequence = Self.keyed.order.pre
                var iterator = sequence.iterableMakeIterator()
                Benchmark.consume(iterator.next(maximumCount: Cardinal(UInt(1))).count)
            }
        }

        @Test
        func `__TreeKeyedOrder.Post.Sequence.makeIterator()`() {
            Self.record("__TreeKeyedOrder.Post.Sequence.makeIterator()", expected: 10) {
                var iterator: __TreeKeyedOrder.Post.Iterator<__TreeColumn.Keyed<Int, Int>> = Self.keyed.order.post.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `__TreeKeyedOrder.Post.Iterator.next()`() {
            Self.record("__TreeKeyedOrder.Post.Iterator.next()", expected: 10) {
                var iterator: __TreeKeyedOrder.Post.Iterator<__TreeColumn.Keyed<Int, Int>> = Self.keyed.order.post.makeIterator()
                var sum = 0
                while let value = iterator.next() { sum += value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__TreeKeyedOrder.Post.Sequence.iterableMakeIterator()`() {
            Self.record("__TreeKeyedOrder.Post.Sequence.iterableMakeIterator()", expected: 11) {
                let sequence = Self.keyed.order.post
                var iterator = sequence.iterableMakeIterator()
                Benchmark.consume(iterator.next(maximumCount: Cardinal(UInt(1))).count)
            }
        }

        @Test
        func `__TreeKeyedOrder.Level.Sequence.makeIterator()`() {
            Self.record("__TreeKeyedOrder.Level.Sequence.makeIterator()", expected: 7) {
                var iterator: __TreeKeyedOrder.Level.Iterator<__TreeColumn.Keyed<Int, Int>> = Self.keyed.order.level.makeIterator()
                Benchmark.consume(iterator.next())
            }
        }

        @Test
        func `__TreeKeyedOrder.Level.Iterator.next()`() {
            Self.record("__TreeKeyedOrder.Level.Iterator.next()", expected: 7) {
                var iterator: __TreeKeyedOrder.Level.Iterator<__TreeColumn.Keyed<Int, Int>> = Self.keyed.order.level.makeIterator()
                var sum = 0
                while let value = iterator.next() { sum += value }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `__TreeKeyedOrder.Level.Sequence.iterableMakeIterator()`() {
            Self.record("__TreeKeyedOrder.Level.Sequence.iterableMakeIterator()", expected: 8) {
                let sequence = Self.keyed.order.level
                var iterator = sequence.iterableMakeIterator()
                Benchmark.consume(iterator.next(maximumCount: Cardinal(UInt(1))).count)
            }
        }
    }
#endif
