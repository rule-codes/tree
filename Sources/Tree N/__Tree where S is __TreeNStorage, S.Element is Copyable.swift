#if Sequence
    import Storage
    public import Store
    public import Tree

    extension __Tree where S: __TreeNStorage, S.Element: Copyable {

        @inlinable
        package func _value(of handle: Store.Generational.Handle) -> S.Element? {
            _storage._withElement(at: handle) { $0 }
        }
    }

    extension __Tree where S: __TreeNStorage, S.Element: Copyable {

        @inlinable
        public var order: __TreeNOrder.Traversal<S> {
            __TreeNOrder.Traversal<S>(tree: self)
        }
    }
#endif
