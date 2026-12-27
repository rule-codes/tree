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
        self._column = .init(Self._fitting { () throws(Memory.Pool.Error) in try .init(slotCapacity: 1) })
        self.rootHandle = nil
    }

    @inlinable
    public init() where Element: Copyable, ChildLinks: Copyable {
        self._column = .init(Self._fitting { () throws(Memory.Pool.Error) in try .init(slotCapacity: 1) })
        self.rootHandle = nil
    }

    @inlinable
    public init(minimumCapacity: Index<Element>.Count) throws(__TreePosition.Error) {
        self._column = .init(try Self._slots(Swift::max(minimumCapacity.retag(Slot.self), 1)))
        self.rootHandle = nil
    }

    @inlinable
    public init(minimumCapacity: Index<Element>.Count) throws(__TreePosition.Error)
    where Element: Copyable, ChildLinks: Copyable {
        self._column = .init(try Self._slots(Swift::max(minimumCapacity.retag(Slot.self), 1)))
        self.rootHandle = nil
    }
}

extension __TreeArena where Element: ~Copyable {

    @usableFromInline
    typealias Slot = __TreeNode<Element, ChildLinks>

    @inlinable
    static func _slots(
        _ capacity: Index<Slot>.Count
    ) throws(__TreePosition.Error) -> Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot> {
        do throws(Memory.Pool.Error) {
            return try .init(slotCapacity: capacity)
        } catch {
            throw .invalidCapacity
        }
    }

    @inlinable
    package static func _fitting<R: ~Copyable>(_ body: () throws(Memory.Pool.Error) -> R) -> R {
        do throws(Memory.Pool.Error) {
            return try body()
        } catch {
            preconditionFailure("the nodes do not fit in the address space")
        }
    }

    @inlinable
    static func _double(_ column: inout Storage<Memory.Allocator<Memory.Heap>.Pool>.Generational<Slot>) {
        let doubled = Index<Slot>.Count(UInt(bitPattern: 2 &* Int(bitPattern: column.capacity)))
        _fitting { () throws(Memory.Pool.Error) in try column.reserve(minimum: doubled) }
    }

    @inlinable
    public var count: Index<Element>.Count {
        _column.read { $0.count }.retag(Element.self)
    }

    @inlinable
    public func handle(at position: __TreePosition) -> Store.Generational.Handle? {
        let handle = Store.Generational.Handle(
            index: position.index.ordinal,
            generation: Cardinal(UInt(bitPattern: position.token))
        )
        return contains(handle) ? handle : nil
    }

    @inlinable
    public func contains(_ handle: Store.Generational.Handle) -> Bool {
        _column.read { $0.contains(handle) }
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
    public mutating func remove(_ handle: Store.Generational.Handle) -> Element? {
        guard let node = _column.modify({ $0.remove(handle) }) else { return nil }
        return node.element
    }

    @inlinable
    public mutating func removeAll() {
        _column.modify { $0.removeAll() }
        rootHandle = nil
    }

    @inlinable
    @inline(__always)
    func _read<R: ~Copyable>(
        _ handle: Store.Generational.Handle,
        _ body: (borrowing Slot) -> R
    ) -> R? {
        _column.read { $0.contains(handle) ? body($0[handle]) : nil }
    }

    @inlinable
    @inline(__always)
    mutating func _modify<R: ~Copyable>(
        _ handle: Store.Generational.Handle,
        _ body: (inout Slot) -> R
    ) -> R? {
        _column.modify { $0.contains(handle) ? body(&$0[handle]) : nil }
    }

    @inlinable
    public func parent(of handle: Store.Generational.Handle) -> Store.Generational.Handle? {
        _read(handle) { $0.parentHandle }.flatMap { $0 }
    }

    @inlinable
    public func withElement<R: ~Copyable>(
        at handle: Store.Generational.Handle,
        _ body: (borrowing Element) -> R
    ) -> R? {
        _column.read { $0.contains(handle) ? body($0[handle].element) : nil }
    }

    @inlinable
    public func links<R: ~Copyable>(
        at handle: Store.Generational.Handle,
        _ body: (borrowing ChildLinks) -> R
    ) -> R? {
        _column.read { $0.contains(handle) ? body($0[handle].links) : nil }
    }

    @inlinable
    public mutating func links<R: ~Copyable>(
        mutatingAt handle: Store.Generational.Handle,
        _ body: (inout ChildLinks) -> R
    ) -> R? {
        _modify(handle) { body(&$0.links) }
    }

    @inlinable
    public mutating func withElement<R: ~Copyable>(
        mutatingAt handle: Store.Generational.Handle,
        _ body: (inout Element) -> R
    ) -> R? {
        _modify(handle) { body(&$0.element) }
    }
}

extension __TreeArena: Copyable where Element: Copyable, ChildLinks: Copyable {}

extension __TreeArena: Sendable where Element: Sendable, ChildLinks: Sendable {}
