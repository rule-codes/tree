import Index
import Store
import Tagged
import Testing
import Tree

@Suite
struct `Tree Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}

extension `Tree Tests` {

    fileprivate static func makeNested() throws -> Tree<Int> {
        var tree = Tree<Int>()
        let root = try tree.insert(0, at: .root)
        let left = try tree.insert(1, at: .child(of: root, at: 0))
        _ = try tree.insert(2, at: .child(of: root, at: 1))
        _ = try tree.insert(3, at: .child(of: left, at: 0))
        _ = try tree.insert(4, at: .child(of: left, at: 1))
        return tree
    }

    fileprivate static func makeChain() throws -> Tree<Int> {
        var tree = Tree<Int>()
        var position = try tree.insert(0, at: .root)

        for value in 1...4 {
            position = try tree.insert(value, at: .child(of: position, at: 0))
        }
        return tree
    }

    fileprivate static func makeWide() throws -> Tree<Int> {
        var tree = Tree<Int>()
        let root = try tree.insert(0, at: .root)
        _ = try tree.insert(1, at: .child(of: root, at: 0))
        _ = try tree.insert(2, at: .child(of: root, at: 1))
        _ = try tree.insert(3, at: .child(of: root, at: 2))
        _ = try tree.insert(4, at: .child(of: root, at: 3))
        _ = try tree.insert(5, at: .child(of: root, at: 4))
        return tree
    }

    fileprivate static func pre(_ tree: borrowing Tree<Int>) -> [Int] {
        var result: [Int] = []
        tree.forEach.pre { result.append($0) }
        return result
    }

    fileprivate static func post(_ tree: borrowing Tree<Int>) -> [Int] {
        var result: [Int] = []
        tree.forEach.post { result.append($0) }
        return result
    }

    fileprivate static func level(_ tree: borrowing Tree<Int>) -> [Int] {
        var result: [Int] = []
        tree.forEach.level { result.append($0) }
        return result
    }
}

extension `Tree Tests`.Unit {
    @Test
    func `pre / post / level order on the nested fixture`() throws {
        let tree = try `Tree Tests`.makeNested()
        #expect(`Tree Tests`.pre(tree) == [0, 1, 3, 4, 2])
        #expect(`Tree Tests`.post(tree) == [3, 4, 1, 2, 0])
        #expect(`Tree Tests`.level(tree) == [0, 1, 2, 3, 4])
    }

    @Test
    func `post-order visits every node across shapes`() throws {
        #expect(`Tree Tests`.post(try `Tree Tests`.makeNested()) == [3, 4, 1, 2, 0])
        #expect(`Tree Tests`.post(try `Tree Tests`.makeChain()) == [4, 3, 2, 1, 0])
        #expect(`Tree Tests`.post(try `Tree Tests`.makeWide()) == [1, 2, 3, 4, 5, 0])
    }
}

extension `Tree Tests`.Unit {
    @Test
    func `prune at root frees every slot`() throws {
        var tree = try `Tree Tests`.makeNested()
        #expect(tree.count == 5)
        let root = try #require(tree.root)
        try tree.prune(at: root)
        #expect(tree.isEmpty)
        #expect(tree.count == 0)
        #expect(tree.root == nil)
    }

    @Test
    func `prune of an interior node frees exactly that subtree`() throws {
        var tree = try `Tree Tests`.makeNested()
        let root = try #require(tree.root)
        let leftChild = tree.child.leftmost(of: root)
        let left = try #require(leftChild)
        try tree.prune(at: left)
        #expect(tree.count == 2)
        #expect(`Tree Tests`.pre(tree) == [0, 2])
        #expect(`Tree Tests`.post(tree) == [2, 0])
    }
}

extension `Tree Tests`.Unit {
    @Test
    func `child view: at / count / leftmost / rightmost`() throws {
        let tree = try `Tree Tests`.makeWide()
        let root = try #require(tree.root)

        let rootChildCount = tree.child.count(of: root)
        #expect(rootChildCount == 5)
        let firstOpt = tree.child.at(0, of: root)
        let lastOpt = tree.child.at(4, of: root)
        let first = try #require(firstOpt)
        let last = try #require(lastOpt)
        let leftmost = tree.child.leftmost(of: root)
        let rightmost = tree.child.rightmost(of: root)
        #expect(leftmost == first)
        #expect(rightmost == last)
        #expect(tree.peek(at: first) == 1)
        #expect(tree.peek(at: last) == 5)

        let firstChildCount = tree.child.count(of: first)
        #expect(firstChildCount == 0)
        let firstLeftmost = tree.child.leftmost(of: first)
        #expect(firstLeftmost == nil)
    }
}

extension `Tree Tests`.Unit {
    @Test
    func `positions survive growth (1,000-node chain)`() throws {
        var tree = Tree<Int>()
        var positions: [Tree<Int>.Position] = []
        positions.append(try tree.insert(0, at: .root))

        for value in 1...1000 {
            positions.append(try tree.insert(value, at: .child(of: positions[value - 1], at: 0)))
        }
        #expect(tree.count == 1001)

        for (value, position) in positions.enumerated() {
            #expect(tree.peek(at: position) == value)
        }
    }
}

extension `Tree Tests`.Unit {
    @Test
    func `mutating a copy leaves the original intact`() throws {
        let original = try `Tree Tests`.makeNested()
        var copy = original
        let copyRoot = try #require(copy.root)
        try copy.prune(at: copyRoot)
        #expect(copy.isEmpty)

        #expect(original.count == 5)
        #expect(`Tree Tests`.post(original) == [3, 4, 1, 2, 0])
    }
}

extension `Tree Tests`.Unit {
    @Test
    func `a stale position (after removal) is rejected`() throws {
        var tree = try `Tree Tests`.makeWide()
        let root = try #require(tree.root)

        let leafChild = tree.child.leftmost(of: root)
        let leaf = try #require(leafChild)
        try tree.validate(leaf)
        try tree.remove(at: leaf)

        #expect(throws: __TreeError.self) { try tree.validate(leaf) }
        #expect(tree.peek(at: leaf) == nil)
    }
}

extension `Tree Tests`.`Edge Case` {
    @Test
    func `empty and single-node traversals`() throws {
        let empty = Tree<Int>()
        #expect(`Tree Tests`.post(empty) == [])

        var single = Tree<Int>()
        _ = try single.insert(42, at: .root)
        #expect(`Tree Tests`.pre(single) == [42])
        #expect(`Tree Tests`.post(single) == [42])
    }

    @Test
    func `prune on a single-node tree empties it`() throws {
        var tree = Tree<Int>()
        let root = try tree.insert(42, at: .root)
        try tree.prune(at: root)
        #expect(tree.isEmpty)
        #expect(tree.count == 0)
    }
}

extension `Tree Tests`.Unit {

    @Test
    func `move-only element flows through the canonical door`() throws {
        struct MoveOnly: ~Copyable { var payload: Int }

        var tree = Tree<MoveOnly>()
        let root = try tree.insert(MoveOnly(payload: 7), at: .root)
        _ = try tree.insert(MoveOnly(payload: 8), at: .child(of: root, at: 0))

        let count = tree.count
        #expect(count == 2)

        let _: Tree<MoveOnly>.Position = root
        let _: Tree<MoveOnly>.Error? = nil
    }
}

extension `Tree Tests`.Unit {

    @Test
    func `removing or pruning the last node empties the tree`() throws {
        var tree = Tree<Int>()
        #expect(try tree.remove(at: try tree.insert(1, at: .root)) == 1)
        #expect(tree.root == nil)
        #expect(try tree.insert(2, at: .root) == tree.root)
    }

    @Test
    func `height counts the levels below the root`() throws {
        #expect(Tree<Int>().height == nil)
        #expect(try `Tree Tests`.makeWide().height == 1)
        #expect(try `Tree Tests`.makeNested().height == 2)
        #expect(try `Tree Tests`.makeChain().height == 4)
    }

    @Test
    func `a copyable tree of one element can be made with room for more`() throws {
        var tree = try Tree<Int>(minimumCapacity: 0)
        let root = try tree.insert(1, at: .root)
        #expect(tree.peek(at: root) == 1)
    }
}

extension `Tree Tests`.`Edge Case` {

    @Test
    func `an empty tree is visited in no order`() {
        let tree = Tree<Int>()
        #expect(`Tree Tests`.pre(tree) == [])
        #expect(`Tree Tests`.post(tree) == [])
        #expect(`Tree Tests`.level(tree) == [])
    }

    @Test
    func `a removed node has no children, no parent and no element`() throws {
        var tree = try `Tree Tests`.makeWide()
        let root = try #require(tree.root)
        let rightmost = tree.child.rightmost(of: root)
        let leaf = try #require(rightmost)
        #expect(tree.child.rightmost(of: leaf) == nil)
        #expect(tree.isLeaf(leaf))
        try tree.remove(at: leaf)

        #expect(!tree.isLeaf(leaf))
        #expect(tree.parent(of: leaf) == nil)
        #expect(tree.child.count(of: leaf) == nil)
        #expect(tree.child.at(0, of: leaf) == nil)
        #expect(tree.child.leftmost(of: leaf) == nil)
        #expect(tree.child.rightmost(of: leaf) == nil)
        #expect(tree.modify(at: leaf) { $0 += 1 } == nil)
        #expect(throws: __TreeError.invalidPosition) { try tree.insert(9, at: .child(of: leaf, at: 0)) }
        #expect(throws: __TreeError.invalidPosition) { try tree.remove(at: leaf) }
        #expect(throws: __TreeError.invalidPosition) { try tree.prune(at: leaf) }
        #expect(tree.count == 5)
    }

    @Test
    func `the handle of a removed node gives nothing`() throws {
        var tree = try `Tree Tests`.makeWide()
        let root = try #require(tree.root)
        let leftmost = tree.child.leftmost(of: root)
        let leaf = try #require(leftmost)
        let live = tree._liveHandle(leaf)
        let handle = try #require(live)
        #expect(tree._withElement(at: handle) { $0 } == 1)
        #expect(tree._childCount(at: handle) == 0)
        try tree.remove(at: leaf)

        #expect(tree._withElement(at: handle) { $0 } == nil)
        #expect(tree._childCount(at: handle) == nil)
        tree._forEachChild(at: handle) { _ in Issue.record("a removed node has no child") }
        #expect(throws: __TreeError.invalidPosition) { try tree._remove(handle) }
        #expect(tree.count == 5)
    }

    @Test
    func `a handle past the largest index is no node`() throws {
        let tree = try `Tree Tests`.makeNested()
        let position = tree._position(of: Store.Generational.Handle(index: Ordinal(.max), generation: Cardinal(UInt.max)))
        #expect(position.token == -1)
        #expect(tree.peek(at: position) == nil)
        #expect(tree._liveHandle(position) == nil)
    }
}
