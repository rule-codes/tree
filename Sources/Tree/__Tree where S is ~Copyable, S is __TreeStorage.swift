public import Buffer_Ring
public import Index
public import Memory
public import Memory_Small
public import Queue
public import Stack
public import Storage
public import Store

extension __Tree where S: __TreeStorage & ~Copyable {

    public typealias InsertPosition = __TreeInsertPosition<S.Address>

    @inlinable
    public var count: Index::Index<S.Element>.Count {

        storage._count
    }

    @inlinable
    public func _position(of handle: Store.Generational.Handle) -> __TreePosition {
        __TreePosition(index: handle.index, token: handle.generation)
    }

    @inlinable
    package func _decode(
        _ position: __TreePosition
    ) throws(Position.Error) -> Store.Generational.Handle {
        guard let handle = storage._liveHandle(position) else { throw .invalidPosition }
        return handle
    }

    @inlinable
    public var isEmpty: Bool { storage._rootHandle == nil }

    @inlinable
    public var root: __TreePosition? {
        guard let rootHandle = storage._rootHandle else { return nil }
        return _position(of: rootHandle)
    }

    @inlinable
    public func validate(_ position: __TreePosition) throws(Position.Error) {
        _ = try _decode(position)
    }

    @inlinable
    public func _child(of position: __TreePosition, at address: S.Address) -> __TreePosition? {

        guard let handle = storage._liveHandle(position),
            let childHandle = storage._childHandle(at: handle, address: address)
        else { return nil }
        return _position(of: childHandle)
    }

    @inlinable
    public func parent(of position: __TreePosition) -> __TreePosition? {

        guard let handle = storage._liveHandle(position),
            let parentHandle = storage._parentHandle(of: handle)
        else { return nil }
        return _position(of: parentHandle)
    }

    @inlinable
    public func _childCount(at handle: Store.Generational.Handle) -> Index::Index<S.Element>.Count? {
        storage._childCount(at: handle)
    }

    @inlinable
    public func _forEachChild(
        at handle: Store.Generational.Handle,
        _ body: (Store.Generational.Handle) -> Void
    ) {
        storage._forEachChild(at: handle, body)
    }

    @inlinable
    public func _liveHandle(_ position: __TreePosition) -> Store.Generational.Handle? {
        storage._liveHandle(position)
    }

    @inlinable
    public func isLeaf(_ position: __TreePosition) -> Bool {

        guard let handle = storage._liveHandle(position) else { return false }
        return storage._childCount(at: handle) == .zero
    }

    @inlinable
    public func peek<R: ~Copyable>(
        at position: __TreePosition,
        _ body: (borrowing S.Element) -> R
    ) -> R? {

        guard let handle = storage._liveHandle(position) else { return nil }
        return storage._withElement(at: handle, body)
    }

    @inlinable
    public func _withElement<R: ~Copyable>(
        at handle: Store.Generational.Handle,
        _ body: (borrowing S.Element) -> R
    ) -> R? {
        storage._withElement(at: handle, body)
    }

    @inlinable
    @discardableResult
    public mutating func modify<R: ~Copyable>(
        at position: __TreePosition,
        _ body: (inout S.Element) -> R
    ) -> R? {

        guard let handle = storage._liveHandle(position) else { return nil }
        return storage._withElementMut(at: handle, body)
    }

    @inlinable
    @discardableResult
    public mutating func insert(
        _ element: consuming S.Element,
        at position: __TreeInsertPosition<S.Address>
    ) throws(Position.Error) -> __TreePosition {
        switch position {
        case .root:
            guard storage._rootHandle == nil else { throw .rootOccupied }
            let handle = storage._insertNode(element, parent: nil)
            storage._rootHandle = handle
            return _position(of: handle)

        case .child(of: let parent, at: let address):
            let parentHandle = try _decode(parent)
            try storage._validateLink(to: parentHandle, at: address)
            let handle = storage._insertNode(element, parent: parentHandle)
            storage._linkChild(handle, to: parentHandle, at: address)
            return _position(of: handle)
        }
    }

    @inlinable
    @discardableResult
    public mutating func remove(at position: __TreePosition) throws(Position.Error) -> S.Element {
        let handle = try _decode(position)
        guard storage._childCount(at: handle) == .zero else { throw .cannotRemoveNonLeaf }
        _detach(handle)
        return try _remove(handle)
    }

    @inlinable
    package mutating func _detach(_ handle: Store.Generational.Handle) {
        if let parentHandle = storage._parentHandle(of: handle) {
            storage._unlinkChild(handle, from: parentHandle)
        } else {
            storage._rootHandle = nil
        }
    }

    @inlinable
    package mutating func _remove(
        _ handle: Store.Generational.Handle
    ) throws(Position.Error) -> S.Element {
        guard let element = storage._removeNode(handle) else { throw .invalidPosition }
        return element
    }

    @inlinable
    public mutating func clear() { storage._removeAll() }

    @inlinable
    public var height: Index::Index<S.Element>.Count? {
        guard let rootHandle = storage._rootHandle else { return nil }
        var deepest: UInt = 0
        var pending = Stack<(handle: Store.Generational.Handle, depth: UInt)>()
        pending.push((rootHandle, 0))
        while let (handle, depth) = pending.pop() {
            deepest = Swift::max(deepest, depth)
            storage._forEachChild(at: handle) { pending.push(($0, depth &+ 1)) }
        }
        return Index::Index<S.Element>.Count(deepest)
    }

    @inlinable
    public mutating func prune(at position: __TreePosition) throws(Position.Error) {
        _prune(try _decode(position))
    }

    @inlinable
    package mutating func _prune(_ handle: Store.Generational.Handle) {
        _detach(handle)

        var pending = Stack<Store.Generational.Handle>()
        var output = Stack<Store.Generational.Handle>()
        pending.push(handle)
        while let current = pending.pop() {
            output.push(current)
            storage._forEachChild(at: current) { pending.push($0) }
        }
        while let current = output.pop() {
            _ = storage._removeNode(current)
        }
    }

    @inlinable
    public func _forEachPreOrder(_ body: (borrowing S.Element) -> Void) {
        guard let rootHandle = storage._rootHandle else { return }
        var pending = Stack<Store.Generational.Handle>()
        pending.push(rootHandle)
        var kids: [Store.Generational.Handle] = []
        while let current = pending.pop() {
            _ = storage._withElement(at: current) { body($0) }
            kids.removeAll(keepingCapacity: true)
            storage._forEachChild(at: current) { kids.append($0) }
            for kid in kids.reversed() { pending.push(kid) }
        }
    }

    @inlinable
    public func _forEachPostOrder(_ body: (borrowing S.Element) -> Void) {
        guard let rootHandle = storage._rootHandle else { return }
        var pending = Stack<Store.Generational.Handle>()
        var output = Stack<Store.Generational.Handle>()
        pending.push(rootHandle)
        while let current = pending.pop() {
            output.push(current)
            storage._forEachChild(at: current) { pending.push($0) }
        }
        while let current = output.pop() {
            _ = storage._withElement(at: current) { body($0) }
        }
    }

    @inlinable
    public func _forEachLevelOrder(_ body: (borrowing S.Element) -> Void) {
        guard let rootHandle = storage._rootHandle else { return }
        var pending = Queue<Store.Generational.Handle>()
        pending.enqueue(rootHandle)
        while let current = pending.dequeue() {
            _ = storage._withElement(at: current) { body($0) }
            storage._forEachChild(at: current) { pending.enqueue($0) }
        }
    }
}

extension __Tree where S: __TreeStorage & ~Copyable, S.Element: Copyable {

    @inlinable
    public func peek(at position: __TreePosition) -> S.Element? {
        peek(at: position) { $0 }
    }
}
