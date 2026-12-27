#if Dictionary
    public import Stack
    public import Storage
    public import Store
    public import Tree

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func forEach<E>(
            _ body: ([Key], Value) throws(E) -> Void
        ) throws(E) {
            guard let rootHandle = _rootHandle else { return }

            var pending = Stack<(handle: Store.Generational.Handle, path: [Key])>()
            pending.push((rootHandle, []))

            while let (handle, path) = pending.pop() {
                if let value = _value(of: handle) { try body(path, value) }

                let children = _children(of: handle)
                for child in children.reversed() {
                    var childPath = path
                    childPath.append(child.key)
                    pending.push((child.handle, childPath))
                }
            }
        }

        @inlinable
        public func forEach<E>(
            _ body: ([Key], Value) async throws(E) -> Void
        ) async throws(E) {
            guard let rootHandle = _rootHandle else { return }

            var pending = Stack<(handle: Store.Generational.Handle, path: [Key])>()
            pending.push((rootHandle, []))

            while let (handle, path) = pending.pop() {
                if let value = _value(of: handle) { try await body(path, value) }

                let children = _children(of: handle)
                for child in children.reversed() {
                    var childPath = path
                    childPath.append(child.key)
                    pending.push((child.handle, childPath))
                }
            }
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @usableFromInline
        static func _collectSubtree(
            of tree: borrowing Self,
            at position: Position,
            path: [Key],
            emit: ([Key], Value) -> Void
        ) {
            var pending: [(position: Position, path: [Key])] = [(position, path)]

            while let (pos, currentPath) = pending.popLast() {
                if let value = tree.peek(at: pos) {
                    emit(currentPath, value)
                }

                if let children = tree.children(of: pos) {

                    for (key, childPos) in children.reversed() {
                        pending.append((childPos, currentPath + [key]))
                    }
                }
            }
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        package func _value(of handle: Store.Generational.Handle) -> Value? {
            _storage._withElement(at: handle) { $0 }
        }

        @inlinable
        package mutating func _setValue(at handle: Store.Generational.Handle, _ value: Value) {
            _ = _storage._withElementMut(at: handle) { $0 = value }
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func value(at keyPath: some Swift::Sequence<Key>) -> Value? {
            guard let pos = position(at: keyPath) else { return nil }
            return peek(at: pos)
        }

        @inlinable
        public mutating func update(
            _ newValue: Value,
            at keyPath: some Swift::Sequence<Key>
        ) throws(Self.Error) {
            guard let pos = position(at: keyPath) else {
                throw .invalidPosition
            }
            try update(at: pos, newValue)
        }

        @inlinable
        @discardableResult
        public mutating func insert(
            _ value: Value,
            at keyPath: [Key],
            intermediateValue: (Key) -> Value
        ) throws(Self.Error) -> Position {
            _insert(value, at: keyPath, intermediateValue: intermediateValue)
        }

        @inlinable
        package mutating func _insert(
            _ value: Value,
            at keyPath: [Key],
            intermediateValue: (Key) -> Value
        ) -> Position {
            guard let firstKey = keyPath.first, let terminalKey = keyPath.last else {
                return _position(of: _setRoot(value))
            }

            var current = _rootHandle ?? _setRoot(intermediateValue(firstKey))
            for key in keyPath.dropLast() {
                current =
                    _childHandle(of: current, key: key)
                    ?? _insertChild(intermediateValue(key), of: current, at: key)
            }

            guard let existing = _childHandle(of: current, key: terminalKey) else {
                return _position(of: _insertChild(value, of: current, at: terminalKey))
            }
            _setValue(at: existing, value)
            return _position(of: existing)
        }

        @inlinable
        package mutating func _setRoot(_ value: Value) -> Store.Generational.Handle {
            if let rootHandle = _rootHandle {
                _setValue(at: rootHandle, value)
                return rootHandle
            }
            let handle = _insertNode(value, parent: nil)
            _rootHandle = handle
            return handle
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func map<U>(_ transform: (Value) -> U) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            var result = __Tree<__TreeColumn.Keyed<U, Key>>()
            guard let rootHandle = _rootHandle else { return result }

            var pending = Stack<
                (
                    source: Store.Generational.Handle, parentHandle: Store.Generational.Handle?,
                    parentKey: Key?
                )
            >()
            pending.push((rootHandle, nil, nil))

            while let (sourceHandle, destParentHandle, key) = pending.pop(),
                let value = _value(of: sourceHandle)
            {
                let handle = result._attach(transform(value), to: destParentHandle, at: key)

                let children = _children(of: sourceHandle)
                for child in children.reversed() {
                    pending.push((child.handle, handle, child.key))
                }
            }

            return result
        }

        @inlinable
        public func map<U, E>(
            _ transform: ([Key], Value) throws(E) -> U
        ) throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try compactMap { path, value throws(E) -> U? in
                try transform(path, value)
            }
        }

        @inlinable
        public func map<U, E>(
            _ transform: ([Key], Value) throws(E) -> (U, recursivelyApply: Bool)
        ) throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try compactMap { path, value throws(E) in
                try transform(path, value) as (U, recursivelyApply: Bool)?
            }
        }

        @inlinable
        public func compactMap<U, E>(
            _ transform: ([Key], Value) throws(E) -> U?
        ) throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try compactMap { path, value throws(E) in
                try transform(path, value).map { ($0, recursivelyApply: false) }
            }
        }

        @inlinable
        public func compactMap<U, E>(
            _ transform: ([Key], Value) throws(E) -> (U, recursivelyApply: Bool)?
        ) throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            var result = __Tree<__TreeColumn.Keyed<U, Key>>()
            guard let rootHandle = _rootHandle else { return result }

            var pending = Stack<
                (
                    source: Store.Generational.Handle,
                    destParent: Store.Generational.Handle?,
                    parentKey: Key?,
                    path: [Key],
                    broadcast: U?
                )
            >()
            pending.push((rootHandle, nil, nil, [], nil))

            while let (sourceHandle, destParentHandle, key, path, broadcast) = pending.pop() {
                let newValue: U
                let shouldBroadcast: Bool

                if let broadcastValue = broadcast {
                    newValue = broadcastValue
                    shouldBroadcast = true
                } else if let value = _value(of: sourceHandle),
                    let transformed = try transform(path, value)
                {
                    newValue = transformed.0
                    shouldBroadcast = transformed.recursivelyApply
                } else {
                    continue
                }

                let handle = result._attach(newValue, to: destParentHandle, at: key)

                let children = _children(of: sourceHandle)
                for child in children.reversed() {
                    var childPath = path
                    childPath.append(child.key)
                    pending.push(
                        (
                            child.handle,
                            handle,
                            child.key,
                            childPath,
                            shouldBroadcast ? newValue : nil
                        )
                    )
                }
            }

            return result
        }

        @inlinable
        public func compactMap<U>(_ transform: (Value) -> U?) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            var result = __Tree<__TreeColumn.Keyed<U, Key>>()
            guard let rootHandle = _rootHandle, let rootValue = _value(of: rootHandle).flatMap(transform)
            else { return result }

            let rootDest = result._insertNode(rootValue, parent: nil)
            result._rootHandle = rootDest

            var pending = Stack<
                (source: Store.Generational.Handle, destParent: Store.Generational.Handle)
            >()
            pending.push((rootHandle, rootDest))

            while let (sourceHandle, destParentHandle) = pending.pop() {
                for (childKey, childHandle) in _children(of: sourceHandle) {
                    guard let childValue = _value(of: childHandle).flatMap(transform) else { continue }
                    let childDest = result._insertChild(childValue, of: destParentHandle, at: childKey)

                    pending.push((childHandle, childDest))
                }
            }

            return result
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func map<U, E>(
            _ transform: ([Key], Value) async throws(E) -> U
        ) async throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try await compactMap { path, value async throws(E) -> U? in
                try await transform(path, value)
            }
        }

        @inlinable
        public func map<U, E>(
            _ transform: ([Key], Value) async throws(E) -> (U, recursivelyApply: Bool)
        ) async throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try await compactMap { path, value async throws(E) in
                try await transform(path, value) as (U, recursivelyApply: Bool)?
            }
        }

        @inlinable
        public func compactMap<U, E>(
            _ transform: ([Key], Value) async throws(E) -> U?
        ) async throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try await compactMap { path, value async throws(E) in
                try await transform(path, value).map { ($0, recursivelyApply: false) }
            }
        }

        @inlinable
        public func compactMap<U, E>(
            _ transform: ([Key], Value) async throws(E) -> (U, recursivelyApply: Bool)?
        ) async throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            var result = __Tree<__TreeColumn.Keyed<U, Key>>()
            guard let rootHandle = _rootHandle else { return result }

            var pending = Stack<
                (
                    source: Store.Generational.Handle,
                    destParent: Store.Generational.Handle?,
                    parentKey: Key?,
                    path: [Key],
                    broadcast: U?
                )
            >()
            pending.push((rootHandle, nil, nil, [], nil))

            while let (sourceHandle, destParentHandle, key, path, broadcast) = pending.pop() {
                let newValue: U
                let shouldBroadcast: Bool

                if let broadcastValue = broadcast {
                    newValue = broadcastValue
                    shouldBroadcast = true
                } else if let value = _value(of: sourceHandle),
                    let transformed = try await transform(path, value)
                {
                    newValue = transformed.0
                    shouldBroadcast = transformed.recursivelyApply
                } else {
                    continue
                }

                let handle = result._attach(newValue, to: destParentHandle, at: key)

                let children = _children(of: sourceHandle)
                for child in children.reversed() {
                    var childPath = path
                    childPath.append(child.key)
                    pending.push(
                        (
                            child.handle,
                            handle,
                            child.key,
                            childPath,
                            shouldBroadcast ? newValue : nil
                        )
                    )
                }
            }

            return result
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public mutating func prune(where shouldRemove: (Value) -> Bool) {
            guard let rootHandle = _rootHandle else { return }

            if _value(of: rootHandle).map(shouldRemove) == true {
                _prune(rootHandle)
                return
            }

            var doomed: [Store.Generational.Handle] = []
            var pending = Stack<Store.Generational.Handle>()
            pending.push(rootHandle)

            while let handle = pending.pop() {
                for (_, childHandle) in _children(of: handle) {
                    if _value(of: childHandle).map(shouldRemove) == true {
                        doomed.append(childHandle)
                    } else {
                        pending.push(childHandle)
                    }
                }
            }

            for handle in doomed.reversed() { _prune(handle) }
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @_disfavoredOverload
        @inlinable
        public subscript(keyPath: [Key]) -> Value? {
            value(at: keyPath)
        }

        @_disfavoredOverload
        @inlinable
        public subscript(keyPath: Key...) -> Value? {
            self[keyPath]
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public subscript<U>(keyPath: [Key]) -> U? where Value == U? {
            get {

                value(at: keyPath).flatMap { $0 }
            }
            set {
                _ = _insert(newValue, at: keyPath, intermediateValue: { _ in nil })
            }
        }

        @inlinable
        public subscript<U>(keyPath: Key...) -> U? where Value == U? {
            get { self[keyPath] }
            set { self[keyPath] = newValue }
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        @discardableResult
        public mutating func insert<U>(
            _ value: U?,
            at keyPath: [Key]
        ) throws(Self.Error) -> Position where Value == U? {
            _insert(value, at: keyPath, intermediateValue: { _ in nil })
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func subtree(at keyPath: some Swift::Sequence<Key>) -> __Tree<__TreeColumn.Keyed<Value, Key>>? {
            guard let position = position(at: keyPath), let sourceHandle = _liveHandle(position),
                let sourceValue = _value(of: sourceHandle)
            else { return nil }

            var result = __Tree<__TreeColumn.Keyed<Value, Key>>()

            let rootDest = result._insertNode(sourceValue, parent: nil)
            result._rootHandle = rootDest

            var pending = Stack<(source: Store.Generational.Handle, dest: Store.Generational.Handle)>()
            pending.push((sourceHandle, rootDest))

            while let (srcHandle, dstHandle) = pending.pop() {
                for (childKey, childHandle) in _children(of: srcHandle) {
                    if let childValue = _value(of: childHandle) {
                        let newChild = result._insertChild(childValue, of: dstHandle, at: childKey)
                        pending.push((childHandle, newChild))
                    }
                }
            }

            return result
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public var order: __TreeKeyedOrder.Traversal<S> {
            __TreeKeyedOrder.Traversal<S>(tree: self)
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func values(
            along keyPath: some Swift::Sequence<Key>
        ) -> [Value?] {
            guard let rootHandle = _rootHandle else { return [] }

            var result: [Value?] = []
            var currentHandle: Store.Generational.Handle? = rootHandle

            for key in keyPath {
                guard let handle = currentHandle else {
                    result.append(nil)
                    continue
                }

                if let childHandle = _childHandle(of: handle, key: key) {
                    result.append(_value(of: childHandle))
                    currentHandle = childHandle
                } else {
                    result.append(nil)
                    currentHandle = nil
                }
            }

            return result
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {
        @inlinable
        public var value: Value? {
            get {
                _rootHandle.flatMap(_value(of:))
            }
            set {
                if let newValue { _ = _setRoot(newValue) }
            }
        }

        @inlinable
        public mutating func update(
            at position: Position,
            _ newValue: Value
        ) throws(Self.Error) {
            guard let handle = _liveHandle(position) else { throw .invalidPosition }
            _setValue(at: handle, newValue)
        }
    }
#endif
