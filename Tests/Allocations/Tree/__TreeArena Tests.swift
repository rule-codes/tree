#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Index
    import Store
    import Testing
    import Tree

    extension Allocations {
        @Test
        func `__TreeArena reads a node without an allocation`() {
            var arena = __TreeArena<Int, Int>()
            let root = arena.insert(1, links: 2, parent: nil)
            let position = __Tree(storage: Fixture())._position(of: root)
            Self.record("__TreeArena.count", expected: 0) { Benchmark.consume(arena.count) }
            Self.record("__TreeArena.contains(_:)", expected: 0) { Benchmark.consume(arena.contains(root)) }
            Self.record("__TreeArena.handle(at:)", expected: 0) { Benchmark.consume(arena.handle(at: position)) }
            Self.record("__TreeArena.parent(of:)", expected: 0) { Benchmark.consume(arena.parent(of: root)) }
            Self.record("__TreeArena.withElement(at:_:)", expected: 0) {
                Benchmark.consume(arena.withElement(at: root) { $0 })
            }
            Self.record("__TreeArena.links(at:_:)", expected: 0) {
                Benchmark.consume(arena.links(at: root) { $0 })
            }
        }

        @Test
        func `__TreeArena changes a node it alone holds without an allocation`() throws {
            var arena = try __TreeArena<Int, Int>(minimumCapacity: 4)
            let root = arena.insert(1, links: 2, parent: nil)
            Self.record("__TreeArena.withElement(mutatingAt:_:)", expected: 0) {
                Benchmark.consume(arena.withElement(mutatingAt: root) { $0 += 1 })
            }
            Self.record("__TreeArena.links(mutatingAt:_:)", expected: 0) {
                Benchmark.consume(arena.links(mutatingAt: root) { $0 += 1 })
            }
            Self.record("__TreeArena.insert(_:links:parent:)", expected: 0) {
                let node = arena.insert(3, links: 4, parent: nil)
                Benchmark.consume(arena.remove(node))
            }
            Self.record("__TreeArena.remove(_:)", expected: 0) { Benchmark.consume(arena.remove(root)) }
            Self.record("__TreeArena.removeAll()", expected: 0) { arena.removeAll() }
        }
    }
#endif
