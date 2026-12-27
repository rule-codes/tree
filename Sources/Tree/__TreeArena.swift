public import Buffer_Sharing
public import Index
public import Memory
public import Storage
public import Store

// UNFROZEN: tree node arena; how it stores nodes can change.
public struct __TreeArena<Element: ~Copyable, ChildLinks>: ~Copyable {

    @usableFromInline
    var _column: Buffer<Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>>.Shared

    public var rootHandle: Store.Generational.Handle?

    @inlinable
    public init() {
        self._column = .init(Self._slots(1))
        self.rootHandle = nil
    }

    @inlinable
    public init() where Element: Copyable, ChildLinks: Copyable {
        self._column = .init(Self._slots(1))
        self.rootHandle = nil
    }

    @inlinable
    public init(minimumCapacity: Index<Element>.Count) {
        let slots = Index<Slot>.Count(UInt(Swift::max(Int(bitPattern: minimumCapacity), 1)))
        self._column = .init(Self._slots(slots))
        self.rootHandle = nil
    }

    @inlinable
    public init(minimumCapacity: Index<Element>.Count)
    where Element: Copyable, ChildLinks: Copyable {
        let slots = Index<Slot>.Count(UInt(Swift::max(Int(bitPattern: minimumCapacity), 1)))
        self._column = .init(Self._slots(slots))
        self.rootHandle = nil
    }
}

extension __TreeArena where Element: ~Copyable {

    @usableFromInline
    typealias Slot = __TreeNode<Element, ChildLinks>

    @inlinable
    static func _slots(
        _ capacity: Index<Slot>.Count
    ) -> Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot> {
        do throws(Memory.Pool.Error) {
            return try Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>(slotCapacity: capacity)
        } catch {
            preconditionFailure("the nodes do not fit in the address space")
        }
    }

    @inlinable
    static func _double(_ column: inout Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>) {
        let doubled = Index<Slot>.Count(UInt(2 &* Int(bitPattern: column.capacity)))
        do throws(Memory.Pool.Error) {
            try column.reserve(minimum: doubled)
        } catch {
            preconditionFailure("the nodes do not fit in the address space")
        }
    }

    @inlinable
    public var count: Index<Element>.Count {
        Index<Element>.Count(UInt(Int(bitPattern: _column.read { $0.count })))
    }

    @inlinable
    public func handle(at position: __TreePosition) -> Store.Generational.Handle? {
        let slot = Int(bitPattern: position.index)
        guard
            slot >= 0,
            let handle = _column.read({ $0.handle(at: Index<Slot>(Ordinal(UInt(slot)))) }),
            UInt32(truncatingIfNeeded: handle.generation) == position.token
        else { return nil }
        return handle
    }

    @inlinable
    public mutating func insert(
        _ element: consuming Element,
        links: consuming ChildLinks,
        parent: Store.Generational.Handle?
    ) -> Store.Generational.Handle {
        _column.modify(
            consuming: Slot(element: element, links: links, parentHandle: parent)
        ) { column, node -> Store.Generational.Handle in
            if column.count == column.capacity {
                Self._double(&column)
            }
            return column.insert(node)
        }
    }

    @inlinable
    public mutating func remove(_ handle: Store.Generational.Handle) -> Element {
        guard let node = _column.modify({ $0.remove(handle) }) else {
            preconditionFailure()
        }
        return node.element
    }

    @inlinable
    public mutating func removeAll() {
        _column.modify { $0.removeAll() }
        rootHandle = nil
    }

    @inlinable
    public func parent(of handle: Store.Generational.Handle) -> Store.Generational.Handle? {
        _column.read { $0[handle].parentHandle }
    }

    @inlinable
    public func withElement<R: ~Copyable>(
        at handle: Store.Generational.Handle,
        _ body: (borrowing Element) -> R
    ) -> R {
        _column.read { body($0[handle].element) }
    }

    @inlinable
    public func links<R: ~Copyable>(
        at handle: Store.Generational.Handle,
        _ body: (borrowing ChildLinks) -> R
    ) -> R {
        _column.read { body($0[handle].links) }
    }

    @inlinable
    public mutating func links<R: ~Copyable>(
        mutatingAt handle: Store.Generational.Handle,
        _ body: (inout ChildLinks) -> R
    ) -> R {
        _column.modify { body(&$0[handle].links) }
    }

    @inlinable
    public mutating func withElement<R: ~Copyable>(
        mutatingAt handle: Store.Generational.Handle,
        _ body: (inout Element) -> R
    ) -> R {
        _column.modify { body(&$0[handle].element) }
    }
}

extension __TreeArena: Copyable where Element: Copyable, ChildLinks: Copyable {}

extension __TreeArena: Sendable where Element: Sendable, ChildLinks: Sendable {}
