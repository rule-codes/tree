#if Sequence
    import Storage
    public import Store
    public import Tree

    extension __Tree where S: __TreeNStorage & ~Copyable {

        public typealias ChildSlot = S.Address

        public typealias Order = __TreeNOrder

        @usableFromInline
        var _rootHandle: Store.Generational.Handle? {
            @inlinable get { _storage._rootHandle }
        }

        @inlinable
        package func _childHandles(of handle: Store.Generational.Handle) -> [Store.Generational.Handle] {
            var children: [Store.Generational.Handle] = []
            _storage._forEachChild(at: handle) { children.append($0) }
            return children
        }

        @inlinable
        package func _childHandle(
            of handle: Store.Generational.Handle,
            at address: S.Address
        ) -> Store.Generational.Handle? {
            _storage._childHandle(at: handle, address: address)
        }
    }
#endif
