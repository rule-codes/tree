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
                try body(path, _value(of: handle))

                let children = _children(of: handle)
                (0..<children.count).reversed().forEach { i in
                    var childPath = path
                    childPath.append(children[i].key)
                    pending.push((children[i].handle, childPath))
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
                try await body(path, _value(of: handle))

                let children = _children(of: handle)
                (0..<children.count).reversed().forEach { i in
                    var childPath = path
                    childPath.append(children[i].key)
                    pending.push((children[i].handle, childPath))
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
        package func _value(of handle: Store.Generational.Handle) -> Value {
            _storage._withElement(at: handle) { $0 }
        }

        @inlinable
        package mutating func _setValue(at handle: Store.Generational.Handle, _ value: Value) {
            _storage._withElementMut(at: handle) { $0 = value }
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
            precondition(!keyPath.isEmpty, "Key path must not be empty")

            let rootHandle: Store.Generational.Handle
            if let existing = _rootHandle {
                rootHandle = existing
            } else {
                rootHandle = _insertNode(intermediateValue(keyPath[0]), parent: nil)
                _rootHandle = rootHandle
            }

            var currentHandle = rootHandle

            for i in keyPath.indices.dropLast() {
                let key = keyPath[i]
                if let childHandle = _childHandle(of: currentHandle, key: key) {
                    currentHandle = childHandle
                } else {
                    let handle = _insertNode(intermediateValue(key), parent: currentHandle)
                    _linkChild(handle, to: currentHandle, at: key)
                    currentHandle = handle
                }
            }

            guard let terminalKey = keyPath.last else {
                preconditionFailure("Key path must not be empty")
            }
            guard let existingChild = _childHandle(of: currentHandle, key: terminalKey) else {
                let handle = _insertNode(value, parent: currentHandle)
                _linkChild(handle, to: currentHandle, at: terminalKey)
                return _position(of: handle)
            }
            _setValue(at: existingChild, value)
            return _position(of: existingChild)
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func mapValues<U>(_ transform: (Value) -> U) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            var result = __Tree<__TreeColumn.Keyed<U, Key>>()
            guard let rootHandle = _rootHandle else { return result }

            var pending = Stack<
                (
                    source: Store.Generational.Handle, parentHandle: Store.Generational.Handle?,
                    parentKey: Key?
                )
            >()
            pending.push((rootHandle, nil, nil))

            while let (sourceHandle, destParentHandle, key) = pending.pop() {
                let newValue = transform(_value(of: sourceHandle))

                let handle = result._insertNode(newValue, parent: destParentHandle)

                if let destParentHandle, let key {
                    result._linkChild(handle, to: destParentHandle, at: key)
                } else {
                    result._rootHandle = handle
                }

                let children = _children(of: sourceHandle)
                (0..<children.count).reversed().forEach { i in
                    pending.push((children[i].handle, handle, children[i].key))
                }
            }

            return result
        }

        @inlinable
        public func mapValues<U, E>(
            _ transform: ([Key], Value) throws(E) -> U
        ) throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try compactMapValues { path, value throws(E) -> U? in
                try transform(path, value)
            }
        }

        @inlinable
        public func mapValues<U, E>(
            _ transform: ([Key], Value) throws(E) -> (U, recursivelyApply: Bool)
        ) throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try compactMapValues { path, value throws(E) in
                try transform(path, value) as (U, recursivelyApply: Bool)?
            }
        }

        @inlinable
        public func compactMapValues<U, E>(
            _ transform: ([Key], Value) throws(E) -> U?
        ) throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try compactMapValues { path, value throws(E) in
                try transform(path, value).map { ($0, recursivelyApply: false) }
            }
        }

        @inlinable
        public func compactMapValues<U, E>(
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
                } else {
                    guard let transformed = try transform(path, _value(of: sourceHandle)) else {
                        continue
                    }
                    newValue = transformed.0
                    shouldBroadcast = transformed.recursivelyApply
                }

                let handle = result._insertNode(newValue, parent: destParentHandle)

                if let destParentHandle, let key {
                    result._linkChild(handle, to: destParentHandle, at: key)
                } else {
                    result._rootHandle = handle
                }

                let children = _children(of: sourceHandle)
                (0..<children.count).reversed().forEach { i in
                    var childPath = path
                    childPath.append(children[i].key)
                    pending.push(
                        (
                            children[i].handle,
                            handle,
                            children[i].key,
                            childPath,
                            shouldBroadcast ? newValue : nil
                        )
                    )
                }
            }

            return result
        }

        @inlinable
        public func compactMapValues<U>(_ transform: (Value) -> U?) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            var result = __Tree<__TreeColumn.Keyed<U, Key>>()
            guard let rootHandle = _rootHandle else { return result }

            guard let rootValue = transform(_value(of: rootHandle)) else { return result }

            let rootDest = result._insertNode(rootValue, parent: nil)
            result._rootHandle = rootDest

            var pending = Stack<
                (source: Store.Generational.Handle, destParent: Store.Generational.Handle)
            >()
            pending.push((rootHandle, rootDest))

            while let (sourceHandle, destParentHandle) = pending.pop() {
                for (childKey, childHandle) in _children(of: sourceHandle) {
                    guard let childValue = transform(_value(of: childHandle)) else { continue }

                    let childDest = result._insertNode(childValue, parent: destParentHandle)
                    result._linkChild(childDest, to: destParentHandle, at: childKey)

                    pending.push((childHandle, childDest))
                }
            }

            return result
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func mapValues<U, E>(
            _ transform: ([Key], Value) async throws(E) -> U
        ) async throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try await compactMapValues { path, value async throws(E) -> U? in
                try await transform(path, value)
            }
        }

        @inlinable
        public func mapValues<U, E>(
            _ transform: ([Key], Value) async throws(E) -> (U, recursivelyApply: Bool)
        ) async throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try await compactMapValues { path, value async throws(E) in
                try await transform(path, value) as (U, recursivelyApply: Bool)?
            }
        }

        @inlinable
        public func compactMapValues<U, E>(
            _ transform: ([Key], Value) async throws(E) -> U?
        ) async throws(E) -> __Tree<__TreeColumn.Keyed<U, Key>> {
            try await compactMapValues { path, value async throws(E) in
                try await transform(path, value).map { ($0, recursivelyApply: false) }
            }
        }

        @inlinable
        public func compactMapValues<U, E>(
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
                } else {
                    guard let transformed = try await transform(path, _value(of: sourceHandle)) else {
                        continue
                    }
                    newValue = transformed.0
                    shouldBroadcast = transformed.recursivelyApply
                }

                let handle = result._insertNode(newValue, parent: destParentHandle)

                if let destParentHandle, let key {
                    result._linkChild(handle, to: destParentHandle, at: key)
                } else {
                    result._rootHandle = handle
                }

                let children = _children(of: sourceHandle)
                (0..<children.count).reversed().forEach { i in
                    var childPath = path
                    childPath.append(children[i].key)
                    pending.push(
                        (
                            children[i].handle,
                            handle,
                            children[i].key,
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

            if shouldRemove(_value(of: rootHandle)) {

                if let root = self.root {
                    do throws(__TreeError) {
                        try removeSubtree(at: root)
                    } catch {

                    }
                }
                return
            }

            var toPrune: [(parentHandle: Store.Generational.Handle, key: Key)] = []
            var pending = Stack<Store.Generational.Handle>()
            pending.push(rootHandle)

            while let handle = pending.pop() {
                for (childKey, childHandle) in _children(of: handle) {
                    if shouldRemove(_value(of: childHandle)) {
                        toPrune.append((parentHandle: handle, key: childKey))
                    } else {
                        pending.push(childHandle)
                    }
                }
            }

            for (parentHandle, key) in toPrune.reversed() {
                guard let childHandle = _childHandle(of: parentHandle, key: key) else { continue }
                do throws(__TreeError) {
                    try removeSubtree(at: _position(of: childHandle))
                } catch {

                }
            }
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

                if keyPath.isEmpty {
                    if root != nil {
                        do throws(Self.Error) {
                            try update(newValue, at: keyPath)
                        } catch {

                        }
                    } else {
                        do throws(Self.Error) {
                            _ = try insert(newValue, at: Insert.Position.root)
                        } catch {

                        }
                    }
                } else {
                    do throws(Self.Error) {
                        _ = try insert(newValue, at: keyPath)
                    } catch {

                    }
                }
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
            if keyPath.isEmpty {
                guard let root else {
                    return try insert(value, at: Insert.Position.root)
                }
                try update(value, at: keyPath)
                return root
            }
            return try insert(value, at: keyPath, intermediateValue: { _ in nil })
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        @inlinable
        public func subtree(at keyPath: some Swift::Sequence<Key>) -> __Tree<__TreeColumn.Keyed<Value, Key>>? {
            guard let pos = position(at: keyPath) else { return nil }
            guard let sourceHandle = _liveHandle(pos) else { return nil }

            var result = __Tree<__TreeColumn.Keyed<Value, Key>>()

            let rootDest = result._insertNode(_value(of: sourceHandle), parent: nil)
            result._rootHandle = rootDest

            var pending = Stack<(source: Store.Generational.Handle, dest: Store.Generational.Handle)>()
            pending.push((sourceHandle, rootDest))

            while let (srcHandle, dstHandle) = pending.pop() {
                for (childKey, childHandle) in _children(of: srcHandle) {
                    let newChild = result._insertNode(_value(of: childHandle), parent: dstHandle)
                    result._linkChild(newChild, to: dstHandle, at: childKey)
                    pending.push((childHandle, newChild))
                }
            }

            return result
        }
    }

    extension __Tree where S: __TreeKeyedStorage, S.Element: Copyable {

        public var preOrder: __TreeKeyedOrder.Pre.Sequence<S> {
            __TreeKeyedOrder.Pre.Sequence<S>(tree: self)
        }

        public var postOrder: __TreeKeyedOrder.Post.Sequence<S> {
            __TreeKeyedOrder.Post.Sequence<S>(tree: self)
        }

        public var levelOrder: __TreeKeyedOrder.Level.Sequence<S> {
            __TreeKeyedOrder.Level.Sequence<S>(tree: self)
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
        public var rootValue: Value? {
            get {
                guard let rootHandle = _rootHandle else { return nil }
                return _value(of: rootHandle)
            }
            set {
                guard let newValue else { return }
                if let rootHandle = _rootHandle {
                    _setValue(at: rootHandle, newValue)
                } else {
                    _rootHandle = _insertNode(newValue, parent: nil)
                }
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
