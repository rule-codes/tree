import Index
import Store
import Tree

enum Positional {}

extension Positional {
    struct Column<Element: ~Copyable>: ~Copyable {
        var _arena: __TreeArena<Element, [Store::Store.Generational.Handle]>
        init() { _arena = __TreeArena<Element, [Store::Store.Generational.Handle]>() }
        init(minimumCapacity: Index<Element>.Count) throws(__TreeError) {
            _arena = try __TreeArena<Element, [Store::Store.Generational.Handle]>(
                minimumCapacity: minimumCapacity
            )
        }
        init() where Element: Copyable {
            _arena = __TreeArena<Element, [Store::Store.Generational.Handle]>()
        }
        init(minimumCapacity: Index<Element>.Count) throws(__TreeError) where Element: Copyable {
            _arena = try __TreeArena<Element, [Store::Store.Generational.Handle]>(
                minimumCapacity: minimumCapacity
            )
        }
    }
}

extension Positional.Column where Element: ~Copyable {

    typealias Address = Index<Self>
}

extension Positional.Column: __TreeStorage where Element: ~Copyable {
    var _count: Index<Element>.Count { _arena.count }
    var _rootHandle: Store::Store.Generational.Handle? {
        get { _arena.rootHandle }
        set { _arena.rootHandle = newValue }
    }
    func _liveHandle(_ position: __TreePosition) -> Store::Store.Generational.Handle? {
        _arena.handle(at: position)
    }
    mutating func _insertNode(
        _ element: consuming Element,
        parent: Store::Store.Generational.Handle?
    ) -> Store::Store.Generational.Handle {
        _arena.insert(element, links: [], parent: parent)
    }
    mutating func _removeNode(_ handle: Store::Store.Generational.Handle) -> Element? {
        _arena.remove(handle)
    }
    mutating func _removeAll() { _arena.removeAll() }
    func _parentHandle(of handle: Store::Store.Generational.Handle) -> Store::Store.Generational.Handle? {
        _arena.parent(of: handle)
    }
    func _withElement<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (borrowing Element) -> R
    ) -> R? {
        _arena.withElement(at: handle, body)
    }
    mutating func _withElementMut<R: ~Copyable>(
        at handle: Store::Store.Generational.Handle,
        _ body: (inout Element) -> R
    ) -> R? {
        _arena.withElement(mutatingAt: handle, body)
    }
    func _childHandle(
        at handle: Store::Store.Generational.Handle,
        address index: Index<Self>
    ) -> Store::Store.Generational.Handle? {
        let i = Int(bitPattern: index)
        return _arena.links(at: handle) { $0.indices.contains(i) ? $0[i] : nil }.flatMap { $0 }
    }
    func _validateLink(
        to parent: Store::Store.Generational.Handle,
        at index: Index<Self>
    ) throws(__TreeError) {
        let i = Int(bitPattern: index)
        guard let childCount = _arena.links(at: parent, { $0.count }) else { throw .invalidPosition }
        guard i >= 0, i <= childCount else { throw .childIndexOutOfBounds }
    }
    mutating func _linkChild(
        _ child: Store::Store.Generational.Handle,
        to parent: Store::Store.Generational.Handle,
        at index: Index<Self>
    ) -> Bool {
        let i = Int(bitPattern: index)
        return _arena.links(mutatingAt: parent) { $0.insert(child, at: i) } != nil
    }
    mutating func _unlinkChild(
        _ child: Store::Store.Generational.Handle,
        from parent: Store::Store.Generational.Handle
    ) {
        _ = _arena.links(mutatingAt: parent) {
            if let position = $0.firstIndex(of: child) { $0.remove(at: position) }
        }
    }
    func _childCount(at handle: Store::Store.Generational.Handle) -> Index<Element>.Count? {
        _arena.links(at: handle) { Index<Element>.Count(UInt($0.count)) }
    }
    func _forEachChild(
        at handle: Store::Store.Generational.Handle,
        _ body: (Store::Store.Generational.Handle) -> Void
    ) {
        _ = _arena.links(at: handle) { links in
            links.indices.forEach { index in body(links[index]) }
        }
    }
}

extension Positional.Column: Copyable where Element: Copyable {}

extension Positional.Column: Sendable where Element: Sendable {}

typealias Tree<Element: ~Copyable> = __Tree<Positional.Column<Element>>

extension __Tree where S: ~Copyable {
    init<Element: ~Copyable>() where S == Positional.Column<Element> {
        self.init(storage: Positional.Column<Element>())
    }
    init<Element: ~Copyable>(minimumCapacity: Index::Index<Element>.Count) throws(__TreeError)
    where S == Positional.Column<Element> {
        self.init(storage: try Positional.Column<Element>(minimumCapacity: minimumCapacity))
    }
    init<Element>() where S == Positional.Column<Element> {
        self.init(storage: Positional.Column<Element>())
    }
    init<Element>(minimumCapacity: Index::Index<Element>.Count) throws(__TreeError)
    where S == Positional.Column<Element> {
        self.init(storage: try Positional.Column<Element>(minimumCapacity: minimumCapacity))
    }
}
