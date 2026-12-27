#if Sequence
    public import Index
    internal import Storage
    public import Store
    public import Tree

    extension __TreeColumn {
        // UNFROZEN: tree storage; how it holds nodes can change.
        public struct N<Element: ~Copyable, let n: Int>: ~Copyable {
            @usableFromInline
            var _arena: __TreeArena<Element, InlineArray<n, Store.Generational.Handle?>>

            @inlinable
            public init() {
                _arena = __TreeArena<Element, InlineArray<n, Store.Generational.Handle?>>()
            }

            @inlinable
            public init(minimumCapacity: Index<Element>.Count) throws(__TreePosition.Error) {
                _arena = try __TreeArena<Element, InlineArray<n, Store.Generational.Handle?>>(
                    minimumCapacity: minimumCapacity
                )
            }

            @inlinable
            public init() where Element: Copyable {
                _arena = __TreeArena<Element, InlineArray<n, Store.Generational.Handle?>>()
            }

            @inlinable
            public init(minimumCapacity: Index<Element>.Count) throws(__TreePosition.Error) where Element: Copyable {
                _arena = try __TreeArena<Element, InlineArray<n, Store.Generational.Handle?>>(
                    minimumCapacity: minimumCapacity
                )
            }
        }
    }

    extension __TreeColumn.N: __TreeStorage where Element: ~Copyable {
        @inlinable
        public var _count: Index<Element>.Count { _arena.count }

        @inlinable
        public var _rootHandle: Store.Generational.Handle? {
            get { _arena.rootHandle }
            set { _arena.rootHandle = newValue }
        }

        @inlinable
        public func _liveHandle(_ position: __TreePosition) -> Store.Generational.Handle? {
            _arena.handle(at: position)
        }

        @inlinable
        public mutating func _insertNode(
            _ element: consuming Element,
            parent: Store.Generational.Handle?
        ) -> Store.Generational.Handle {
            _arena.insert(
                element,
                links: InlineArray<n, Store.Generational.Handle?>(repeating: nil),
                parent: parent
            )
        }

        @inlinable
        public mutating func _removeNode(_ handle: Store.Generational.Handle) -> Element? {
            _arena.remove(handle)
        }

        @inlinable
        public mutating func _removeAll() { _arena.removeAll() }

        @inlinable
        public func _parentHandle(of handle: Store.Generational.Handle) -> Store.Generational.Handle? {
            _arena.parent(of: handle)
        }

        @inlinable
        public func _withElement<R: ~Copyable>(
            at handle: Store.Generational.Handle,
            _ body: (borrowing Element) -> R
        ) -> R? {
            _arena.withElement(at: handle, body)
        }

        @inlinable
        public mutating func _withElementMut<R: ~Copyable>(
            at handle: Store.Generational.Handle,
            _ body: (inout Element) -> R
        ) -> R? {
            _arena.withElement(mutatingAt: handle, body)
        }

        @inlinable
        public func _childHandle(
            at handle: Store.Generational.Handle,
            address: __TreeNChildSlot<n>
        ) -> Store.Generational.Handle? {
            _arena.links(at: handle) { $0[address] }.flatMap { $0 }
        }

        @inlinable
        public func _validateLink(
            to parent: Store.Generational.Handle,
            at address: __TreeNChildSlot<n>
        ) throws(__TreePosition.Error) {
            guard let occupied = _arena.links(at: parent, { $0[address] != nil }) else {
                throw .invalidPosition
            }
            if occupied { throw .slotOccupied }
        }

        @inlinable
        @discardableResult
        public mutating func _linkChild(
            _ child: Store.Generational.Handle,
            to parent: Store.Generational.Handle,
            at address: __TreeNChildSlot<n>
        ) -> Bool {
            _arena.contains(child)
                && _arena.links(mutatingAt: parent) { $0[address] = child } != nil
        }

        @inlinable
        public mutating func _unlinkChild(
            _ child: Store.Generational.Handle,
            from parent: Store.Generational.Handle
        ) {
            _ = _arena.links(mutatingAt: parent) { links in
                for slot in links.indices where links[slot] == child {
                    links[slot] = nil
                    return
                }
            }
        }

        @inlinable
        public func _childCount(at handle: Store.Generational.Handle) -> Index<Element>.Count? {
            _arena.links(at: handle) { links in
                var occupied: UInt = 0
                for slot in links.indices where links[slot] != nil { occupied &+= 1 }
                return Index<Element>.Count(occupied)
            }
        }

        @inlinable
        @inline(__always)
        public func _forEachChild(
            at handle: Store.Generational.Handle,
            _ body: (Store.Generational.Handle) -> Void
        ) {
            _ = _arena.links(at: handle) { links in
                for slot in links.indices {
                    if let child = links[slot] { body(child) }
                }
            }
        }
    }

    extension __TreeColumn.N: __TreeNStorage where Element: ~Copyable {}

    extension __TreeColumn.N: Copyable where Element: Copyable {}

    extension __TreeColumn.N: Sendable where Element: Sendable {}

    extension __TreeColumn.N where Element: ~Copyable {
        public typealias Address = __TreeNChildSlot<n>
    }
#endif
