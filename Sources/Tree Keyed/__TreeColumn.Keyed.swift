#if Dictionary
    import Dictionary
    import Dictionary_Ordered
    import Hash_Table_Indexed
    public import Index
    import Storage
    public import Store
    public import Tree

    extension __TreeColumn {

        // UNFROZEN: tree storage; how it holds nodes can change.
        public struct Keyed<Element: ~Copyable, Key: Swift::Hashable>: ~Copyable {

            @usableFromInline
            var _arena: __TreeArena<Element, __TreeKeyedLinks<Key>>

            @inlinable
            public init() { _arena = __TreeArena<Element, __TreeKeyedLinks<Key>>() }

            @inlinable
            public init(minimumCapacity: Index<Element>.Count) {
                _arena = __TreeArena<Element, __TreeKeyedLinks<Key>>(minimumCapacity: minimumCapacity)
            }

            @inlinable
            public init() where Element: Copyable {
                _arena = __TreeArena<Element, __TreeKeyedLinks<Key>>()
            }

            @inlinable
            public init(minimumCapacity: Index<Element>.Count) where Element: Copyable {
                _arena = __TreeArena<Element, __TreeKeyedLinks<Key>>(minimumCapacity: minimumCapacity)
            }
        }
    }

    extension __TreeColumn.Keyed where Element: ~Copyable {

        public typealias Address = Key

        public typealias Error = __TreeKeyedError<Key>
    }

    extension __TreeColumn.Keyed: __TreeStorage where Element: ~Copyable {

        @inlinable
        public var _count: Index<Element>.Count { _arena.count }

        @inlinable
        public var _rootHandle: Store.Generational.Handle? {
            get { _arena.rootHandle }
            set { _arena.rootHandle = newValue }
        }

        @inlinable
        public func _liveHandle(_ position: __TreePosition) -> Store.Generational.Handle? {
            _arena.liveHandle(position)
        }

        @inlinable
        public mutating func _insertNode(
            _ element: consuming Element,
            parent: Store.Generational.Handle?
        ) -> Store.Generational.Handle {
            _arena.insertNode(element, links: __TreeKeyedLinks<Key>(), parent: parent)
        }

        @inlinable
        public mutating func _removeNode(_ handle: Store.Generational.Handle) -> Element {
            _arena.removeNode(handle)
        }

        @inlinable
        public mutating func _removeAll() { _arena.removeAll() }

        @inlinable
        public func _parentHandle(of handle: Store.Generational.Handle) -> Store.Generational.Handle? {
            _arena.parentHandle(of: handle)
        }

        @inlinable
        public func _withElement<R: ~Copyable>(
            at handle: Store.Generational.Handle,
            _ body: (borrowing Element) -> R
        ) -> R {
            _arena.withElement(at: handle, body)
        }

        @inlinable
        public mutating func _withElementMut<R: ~Copyable>(
            at handle: Store.Generational.Handle,
            _ body: (inout Element) -> R
        ) -> R {
            _arena.withElementMut(at: handle, body)
        }

        @inlinable
        public func _childHandle(
            at handle: Store.Generational.Handle,
            address: Key
        ) -> Store.Generational.Handle? {
            _arena.withLinks(at: handle) { $0.children.peek(forKey: address) { $0 } }
        }

        @inlinable
        public func _validateLink(
            to parent: Store.Generational.Handle,
            at address: Key
        ) throws(__TreePosition.Error) {
            let occupied = _arena.withLinks(at: parent) { $0.children.contains(key: address) }
            if occupied { throw .slotOccupied }
        }

        @inlinable
        public mutating func _linkChild(
            _ child: Store.Generational.Handle,
            to parent: Store.Generational.Handle,
            at address: Key
        ) {
            _arena.withLinksMut(at: parent) { _ = $0.children.insert(key: address, value: child) }
            _arena.withLinksMut(at: child) { $0.parentKey = address }
        }

        @inlinable
        public mutating func _unlinkChild(
            _ child: Store.Generational.Handle,
            from parent: Store.Generational.Handle
        ) {
            guard let key = _arena.withLinks(at: child, { $0.parentKey }) else { return }
            _arena.withLinksMut(at: parent) { _ = $0.children.remove(forKey: key) }
        }

        @inlinable
        public func _childCount(at handle: Store.Generational.Handle) -> Index<Element>.Count {
            _arena.withLinks(at: handle) { $0.children.count }.retag(Element.self)
        }

        @inlinable
        public func _forEachChild(
            at handle: Store.Generational.Handle,
            _ body: (Store.Generational.Handle) -> Void
        ) {
            _arena.withLinks(at: handle) { links in
                links.children.forEach { _, child in body(child) }
            }
        }
    }

    extension __TreeColumn.Keyed: __TreeKeyedStorage {

        @inlinable
        public func _parentKey(of handle: Store.Generational.Handle) -> Key? {
            _arena.withLinks(at: handle) { $0.parentKey }
        }

        @inlinable
        public func _children(
            of handle: Store.Generational.Handle
        ) -> [(key: Key, handle: Store.Generational.Handle)] {
            _arena.withLinks(at: handle) { links in
                var out: [(key: Key, handle: Store.Generational.Handle)] = []
                links.children.forEach { key, child in out.append((key, child)) }
                return out
            }
        }
    }

    extension __TreeColumn.Keyed: Copyable where Element: Copyable {}

    extension __TreeColumn.Keyed: Sendable where Element: Sendable, Key: Sendable {}

    extension __Tree where S: ~Copyable {

        @inlinable
        public init<Element: ~Copyable, Key: Swift::Hashable>()
        where S == __TreeColumn.Keyed<Element, Key> {
            self.init(storage: __TreeColumn.Keyed<Element, Key>())
        }

        @inlinable
        public init<Element: ~Copyable, Key: Swift::Hashable>(
            minimumCapacity: Index::Index<Element>.Count
        ) where S == __TreeColumn.Keyed<Element, Key> {
            self.init(storage: __TreeColumn.Keyed<Element, Key>(minimumCapacity: minimumCapacity))
        }

        @inlinable
        public init<Element, Key: Swift::Hashable>()
        where S == __TreeColumn.Keyed<Element, Key> {
            self.init(storage: __TreeColumn.Keyed<Element, Key>())
        }

        @inlinable
        public init<Element, Key: Swift::Hashable>(
            minimumCapacity: Index::Index<Element>.Count
        ) where S == __TreeColumn.Keyed<Element, Key> {
            self.init(storage: __TreeColumn.Keyed<Element, Key>(minimumCapacity: minimumCapacity))
        }

        @inlinable
        public init<Element, Key: Swift::Hashable>(rootValue: consuming Element)
        where S == __TreeColumn.Keyed<Element, Key> {
            self.init(storage: __TreeColumn.Keyed<Element, Key>())
            let handle = _storage._insertNode(rootValue, parent: nil)
            _storage._rootHandle = handle
        }
    }
#endif
