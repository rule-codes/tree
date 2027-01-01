import Index
import Memory
import Standard_Library_Extensions_Test_Support
import Store
import Testing
import Tree

@Suite
struct `__TreeArena Tests` {

    @Test(arguments: [UInt(Int.max), UInt(Int.max) + 1, .max])
    func `an arena whose nodes do not fit in the address space is refused`(_ capacity: UInt) {
        #expect(throws: __TreeError.invalidCapacity) {
            _ = try __TreeArena<Int, Int>(minimumCapacity: Index<Int>.Count(capacity)).count
        }
        #expect(throws: __TreeError.invalidCapacity) {
            _ = try __TreeArena<Unique, Int>(minimumCapacity: Index<Unique>.Count(capacity)).count
        }
    }

    @Test(.hang)
    func `an insert stops where the grown arena does not fit in the address space`() async {
        await #expect(processExitsWith: .failure) {
            __TreeArena<Int, Int>._fitting { () throws(Memory.Pool.Error) in throw .invalidCapacity }
        }
    }

    @Test
    func `an arena made for no nodes takes one`() throws {
        var arena = try __TreeArena<Unique, Int>(minimumCapacity: 0)
        let handle = arena.insert(Unique(value: 7), links: 1, parent: nil)
        #expect(arena.withElement(at: handle) { $0.value } == 7)
        #expect(arena.count == 1)
    }

    @Test
    func `every node keeps its element, links and parent while the arena grows`() throws {
        var arena = __TreeArena<Int, Int>()
        var handles: [Store.Generational.Handle] = []
        for value in 0..<100 {
            handles.append(arena.insert(value, links: -value, parent: handles.last))
        }
        #expect(arena.count == 100)
        #expect(handles.map { arena.withElement(at: $0) { $0 } } == Array(0..<100))
        #expect(handles.map { arena.links(at: $0) { $0 } } == (0..<100).map { -$0 })
        #expect(handles.map { arena.parent(of: $0) } == [nil] + handles.dropLast())
    }

    @Test
    func `a removed node gives nothing, and the node in its place is another`() throws {
        var arena = __TreeArena<Int, Int>()
        let root = arena.insert(1, links: 10, parent: nil)
        let first = arena.insert(2, links: 20, parent: root)
        #expect(arena.contains(first))
        #expect(arena.remove(first) == 2)
        let second = arena.insert(3, links: 30, parent: root)
        #expect(second.index == first.index)

        #expect(!arena.contains(first))
        #expect(arena.remove(first) == nil)
        #expect(arena.parent(of: first) == nil)
        #expect(arena.withElement(at: first) { $0 } == nil)
        #expect(arena.withElement(mutatingAt: first) { $0 += 1 } == nil)
        #expect(arena.links(at: first) { $0 } == nil)
        #expect(arena.links(mutatingAt: first) { $0 += 1 } == nil)
        #expect(arena.withElement(at: second) { $0 } == 3)
        #expect(arena.links(at: second) { $0 } == 30)
    }

    @Test
    func `an emptied arena holds no node and no root`() {
        var arena = __TreeArena<Int, Int>()
        let root = arena.insert(1, links: 0, parent: nil)
        arena.rootHandle = root
        arena.removeAll()
        #expect(arena.rootHandle == nil)
        #expect(arena.count == 0)
        #expect(!arena.contains(root))
    }
}

private struct Unique: ~Copyable {
    let value: Int
}
