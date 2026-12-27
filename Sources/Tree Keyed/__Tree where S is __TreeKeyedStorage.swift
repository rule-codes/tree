#if Dictionary
    import Storage
    public import Store
    public import Tree

    extension __Tree where S: __TreeKeyedStorage {

        @inlinable
        public func key(of position: Position) -> Key? {
            guard let handle = _liveHandle(position) else { return nil }
            return _parentKey(of: handle)
        }

        @inlinable
        public func children(of position: Position) -> [(key: Key, position: Position)]? {
            guard let handle = _liveHandle(position) else { return nil }
            var result: [(key: Key, position: Position)] = []
            for (key, childHandle) in _children(of: handle) {
                result.append((key, _position(of: childHandle)))
            }
            return result
        }

        @inlinable
        public func children(
            of position: Position,
            _ body: (Key, Position) -> Void
        ) {
            guard let handle = _liveHandle(position) else { return }
            for (key, childHandle) in _children(of: handle) {
                body(key, _position(of: childHandle))
            }
        }
    }

    extension __Tree where S: __TreeKeyedStorage {

        public typealias Value = S.Element

        public typealias Key = S.Address

        @usableFromInline
        var _rootHandle: Store.Generational.Handle? {
            @inlinable get { _storage._rootHandle }
            @inlinable set { _storage._rootHandle = newValue }
        }

        @inlinable
        package func _parentHandle(of handle: Store.Generational.Handle) -> Store.Generational.Handle? {
            _storage._parentHandle(of: handle)
        }

        @inlinable
        package func _parentKey(of handle: Store.Generational.Handle) -> Key? {
            _storage._parentKey(of: handle)
        }

        @inlinable
        package func _children(
            of handle: Store.Generational.Handle
        ) -> [(key: Key, handle: Store.Generational.Handle)] {
            _storage._children(of: handle)
        }

        @inlinable
        package func _childHandle(
            of handle: Store.Generational.Handle,
            key: Key
        ) -> Store.Generational.Handle? {
            _storage._childHandle(at: handle, address: key)
        }

        @inlinable
        package mutating func _insertNode(
            _ value: consuming Value,
            parent: Store.Generational.Handle?
        ) -> Store.Generational.Handle {
            _storage._insertNode(value, parent: parent)
        }

        @inlinable
        package mutating func _insertChild(
            _ value: consuming Value,
            of parent: Store.Generational.Handle,
            at key: Key
        ) -> Store.Generational.Handle {
            let child = _storage._insertNode(value, parent: parent)
            _storage._linkChild(child, to: parent, at: key)
            return child
        }
    }

    extension __Tree where S: __TreeKeyedStorage {

        @inlinable
        package mutating func _attach(
            _ value: consuming Value,
            to parent: Store.Generational.Handle?,
            at key: Key?
        ) -> Store.Generational.Handle {
            if let parent, let key { return _insertChild(value, of: parent, at: key) }
            let handle = _insertNode(value, parent: nil)
            _rootHandle = handle
            return handle
        }
    }

    extension __Tree where S: __TreeKeyedStorage {

        @inlinable
        public func path(to position: Position) -> [Key]? {
            guard let handle = _liveHandle(position) else { return nil }

            var path: [Key] = []
            var current = handle

            while let parentKey = _parentKey(of: current), let parentHandle = _parentHandle(of: current) {
                path.append(parentKey)
                current = parentHandle
            }

            path.reverse()
            return path
        }

        @inlinable
        public func position(at keyPath: some Swift::Sequence<Key>) -> Position? {
            guard let rootHandle = _rootHandle else { return nil }

            var current = rootHandle
            for key in keyPath {
                guard let childHandle = _childHandle(of: current, key: key) else {
                    return nil
                }
                current = childHandle
            }

            return _position(of: current)
        }
    }

    extension __Tree where S: __TreeKeyedStorage {
        @inlinable
        @discardableResult
        public mutating func insert(
            _ value: consuming Value,
            at position: Insert.Position
        ) throws(Self.Error) -> Position {
            switch position {
            case .root:
                do throws(__TreeError) {
                    return try insert(value, at: __TreeInsertPosition<Key>.root)
                } catch {
                    throw Self._map(error)
                }

            case .child(of: let parent, let key):
                do throws(__TreeError) {
                    return try insert(value, at: __TreeInsertPosition<Key>.child(of: parent, at: key))
                } catch {
                    throw Self._map(error, key: key)
                }
            }
        }

        @inlinable
        package static func _map(_ error: __TreeError, key: Key? = nil) -> __TreeKeyedError<Key> {
            switch error {
            case .slotOccupied:
                guard let key else { return .invalidPosition }
                return .keyOccupied(key)

            case .rootOccupied: return .rootOccupied
            case .invalidPosition: return .invalidPosition
            case .cannotRemoveNonLeaf: return .cannotRemoveNonLeaf
            case .childIndexOutOfBounds, .invalidCapacity: return .invalidPosition
            }
        }
    }
#endif
