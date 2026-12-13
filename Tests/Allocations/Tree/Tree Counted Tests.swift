#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Index
    import Store
    import Testing
    import Tree

    struct Fixture: __TreeStorage {
        typealias Element = Int
        typealias Address = Int

        var values = InlineArray<4, Int>(repeating: 0)
        var occupied = InlineArray<4, Bool>(repeating: false)
        var parents = InlineArray<4, Int>(repeating: -1)
        var links = InlineArray<8, Int>(repeating: -1)
        var _rootHandle: Store.Generational.Handle?

        static func handle(_ slot: Int) -> Store.Generational.Handle {
            Store.Generational.Handle(index: Ordinal(UInt(slot)), generation: Cardinal(UInt(0)))
        }

        var _count: Index<Int>.Count {
            Index<Int>.Count(UInt(occupied.indices.count { occupied[$0] }))
        }

        func _liveHandle(_ position: __TreePosition) -> Store.Generational.Handle? {
            let slot = Int(bitPattern: position.index)
            guard slot >= 0, slot < 4, occupied[slot], position.token == 0 else { return nil }
            return Self.handle(slot)
        }

        mutating func _insertNode(_ element: consuming Int, parent: Store.Generational.Handle?) -> Store.Generational.Handle {
            var slot = 0
            while occupied[slot] { slot += 1 }
            values[slot] = element
            occupied[slot] = true
            parents[slot] = parent?.index ?? -1
            links[2 * slot] = -1
            links[2 * slot + 1] = -1
            return Self.handle(slot)
        }

        mutating func _removeNode(_ handle: Store.Generational.Handle) -> Int {
            occupied[handle.index] = false
            return values[handle.index]
        }

        mutating func _removeAll() {
            for slot in 0..<4 { occupied[slot] = false }
            _rootHandle = nil
        }

        func _parentHandle(of handle: Store.Generational.Handle) -> Store.Generational.Handle? {
            let parent = parents[handle.index]
            return parent < 0 ? nil : Self.handle(parent)
        }

        func _withElement<R: ~Copyable>(at handle: Store.Generational.Handle, _ body: (borrowing Int) -> R) -> R {
            body(values[handle.index])
        }

        mutating func _withElementMut<R: ~Copyable>(at handle: Store.Generational.Handle, _ body: (inout Int) -> R) -> R {
            body(&values[handle.index])
        }

        func _childHandle(at handle: Store.Generational.Handle, address: Int) -> Store.Generational.Handle? {
            let child = links[2 * handle.index + address]
            return child < 0 ? nil : Self.handle(child)
        }

        func _validateLink(to parent: Store.Generational.Handle, at address: Int) throws(__TreeError) {
            if links[2 * parent.index + address] >= 0 { throw .slotOccupied }
        }

        mutating func _linkChild(_ child: Store.Generational.Handle, to parent: Store.Generational.Handle, at address: Int) {
            links[2 * parent.index + address] = child.index
        }

        mutating func _unlinkChild(_ child: Store.Generational.Handle, from parent: Store.Generational.Handle) {
            for address in 0..<2 where links[2 * parent.index + address] == child.index {
                links[2 * parent.index + address] = -1
            }
        }

        func _childCount(at handle: Store.Generational.Handle) -> Index<Int>.Count {
            Index<Int>.Count(UInt((0..<2).count { links[2 * handle.index + $0] >= 0 }))
        }

        func _forEachChild(at handle: Store.Generational.Handle, _ body: (Store.Generational.Handle) -> Void) {
            for address in 0..<2 {
                let child = links[2 * handle.index + address]
                if child >= 0 { body(Self.handle(child)) }
            }
        }
    }

    extension Allocations {
        static let fixtureTree: __Tree<Fixture> = {
            var tree = __Tree(storage: Fixture())
            do {
                let root = try tree.insert(1, at: .root)
                _ = try tree.insert(2, at: .child(of: root, at: 0))
                _ = try tree.insert(3, at: .child(of: root, at: 1))
            } catch {}
            return tree
        }()

        static var fixtureRoot: __TreePosition { fixtureTree.root! }

        static var fixtureLeft: __TreePosition { fixtureTree.child.at(0, of: fixtureRoot)! }

        @Test
        func `__Tree.count`() {
            Self.record("__Tree.count", expected: 0) { Benchmark.consume(Self.fixtureTree.count) }
        }

        @Test
        func `__Tree.isEmpty`() {
            Self.record("__Tree.isEmpty", expected: 0) { Benchmark.consume(Self.fixtureTree.isEmpty) }
        }

        @Test
        func `__Tree.root`() {
            Self.record("__Tree.root", expected: 0) { Benchmark.consume(Self.fixtureTree.root) }
        }

        @Test
        func `__Tree.height`() {
            Self.record("__Tree.height", expected: 1) { Benchmark.consume(Self.fixtureTree.height) }
        }

        @Test
        func `__Tree.validate(_:)`() {
            let root = Self.fixtureRoot
            Self.record("__Tree.validate(_:)", expected: 0) { do { Benchmark.consume(try Self.fixtureTree.validate(root)) } catch {} }
        }

        @Test
        func `__Tree.parent(of:)`() {
            let left = Self.fixtureLeft
            Self.record("__Tree.parent(of:)", expected: 0) { Benchmark.consume(Self.fixtureTree.parent(of: left)) }
        }

        @Test
        func `__Tree.isLeaf(_:)`() {
            let left = Self.fixtureLeft
            Self.record("__Tree.isLeaf(_:)", expected: 0) { Benchmark.consume(Self.fixtureTree.isLeaf(left)) }
        }

        @Test
        func `__Tree.peek(at:)`() {
            let left = Self.fixtureLeft
            Self.record("__Tree.peek(at:)", expected: 0) { Benchmark.consume(Self.fixtureTree.peek(at: left)) }
        }

        @Test
        func `__Tree.peek(at:_:)`() {
            let left = Self.fixtureLeft
            Self.record("__Tree.peek(at:_:)", expected: 0) {
                Benchmark.consume(Self.fixtureTree.peek(at: left) { $0 * 2 })
            }
        }

        @Test
        func `__Tree.modify(at:_:)`() {
            let left = Self.fixtureLeft
            Self.record("__Tree.modify(at:_:)", expected: 0) {
                var tree = Self.fixtureTree
                tree.modify(at: left) { $0 += 1 }
                Benchmark.consume(tree)
            }
        }

        @Test
        func `__Tree.insert(_:at:)`() {
            let left = Self.fixtureLeft
            Self.record("__Tree.insert(_:at:)", expected: 0) {
                var tree = Self.fixtureTree
                do { Benchmark.consume(try tree.insert(4, at: .child(of: left, at: 0))) } catch {}
            }
        }

        @Test
        func `__Tree.remove(at:)`() {
            let left = Self.fixtureLeft
            Self.record("__Tree.remove(at:)", expected: 0) {
                var tree = Self.fixtureTree
                do { Benchmark.consume(try tree.remove(at: left)) } catch {}
            }
        }

        @Test
        func `__Tree.prune(at:)`() {
            let root = Self.fixtureRoot
            Self.record("__Tree.prune(at:)", expected: 2) {
                var tree = Self.fixtureTree
                do { try tree.prune(at: root) } catch {}
                Benchmark.consume(tree)
            }
        }

        @Test
        func `__Tree.clear()`() {
            Self.record("__Tree.clear()", expected: 0) {
                var tree = Self.fixtureTree
                tree.clear()
                Benchmark.consume(tree)
            }
        }

        @Test
        func `__Tree.take()`() {
            Self.record("__Tree.take()", expected: 0) { Benchmark.consume(Self.fixtureTree.take()) }
        }

        @Test
        func `__TreeProtocol.child`() {
            Self.record("__TreeProtocol.child", expected: 0) { Benchmark.consume(Self.fixtureTree.child.count(of: Self.fixtureRoot)) }
        }

        @Test
        func `__TreeProtocol.forEach`() {
            Self.record("__TreeProtocol.forEach", expected: 3) {
                var sum = 0
                Self.fixtureTree.forEach.level { sum += $0 }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `Property.Borrow.at(_:of:)`() {
            let root = Self.fixtureRoot
            Self.record("Property::Property.Borrow.at(_:of:)", expected: 0) {
                Benchmark.consume(Self.fixtureTree.child.at(1, of: root))
            }
        }

        @Test
        func `Property.Borrow.count(of:)`() {
            let root = Self.fixtureRoot
            Self.record("Property::Property.Borrow.count(of:)", expected: 0) {
                Benchmark.consume(Self.fixtureTree.child.count(of: root))
            }
        }

        @Test
        func `Property.Borrow.leftmost(of:)`() {
            let root = Self.fixtureRoot
            Self.record("Property::Property.Borrow.leftmost(of:)", expected: 0) {
                Benchmark.consume(Self.fixtureTree.child.leftmost(of: root))
            }
        }

        @Test
        func `Property.Borrow.rightmost(of:)`() {
            let root = Self.fixtureRoot
            Self.record("Property::Property.Borrow.rightmost(of:)", expected: 0) {
                Benchmark.consume(Self.fixtureTree.child.rightmost(of: root))
            }
        }

        @Test
        func `Property.Borrow.pre(_:)`() {
            Self.record("Property::Property.Borrow.pre(_:)", expected: 3) {
                var sum = 0
                Self.fixtureTree.forEach.pre { sum += $0 }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `Property.Borrow.post(_:)`() {
            Self.record("Property::Property.Borrow.post(_:)", expected: 2) {
                var sum = 0
                Self.fixtureTree.forEach.post { sum += $0 }
                Benchmark.consume(sum)
            }
        }

        @Test
        func `Property.Borrow.level(_:)`() {
            Self.record("Property::Property.Borrow.level(_:)", expected: 3) {
                var sum = 0
                Self.fixtureTree.forEach.level { sum += $0 }
                Benchmark.consume(sum)
            }
        }
    }
#endif
