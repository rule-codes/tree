#if Dictionary
    public import Iterator
    public import Sequence
    public import Tree

    extension __TreeKeyedOrder.Level {

        @frozen
        public struct Sequence<S: __TreeKeyedStorage> {
            @usableFromInline
            let tree: __Tree<S>

            @inlinable
            init(tree: __Tree<S>) { self.tree = tree }
        }
    }

    extension __TreeKeyedOrder.Level.Sequence: Iterable where S.Element: Copyable {

        @_implements(Iterable,Iterator)
        public typealias IterableIterator =
            Iterator::Iterator.Materializing<__TreeKeyedOrder.Level.Iterator<S>>

        @_lifetime(borrow self)
        @_implements(Iterable,makeIterator())
        @inlinable
        public borrowing func iterableMakeIterator()
            -> Iterator::Iterator.Materializing<__TreeKeyedOrder.Level.Iterator<S>>
        {
            Iterator::Iterator.Materializing(__TreeKeyedOrder.Level.Iterator<S>(tree: tree))
        }
    }

    extension __TreeKeyedOrder.Level.Sequence: Sequenceable where S.Element: Copyable {

        @_implements(Sequenceable,Iterator)
        public typealias SequenceableIterator = __TreeKeyedOrder.Level.Iterator<S>

        @inlinable
        public consuming func makeIterator() -> __TreeKeyedOrder.Level.Iterator<S> {
            __TreeKeyedOrder.Level.Iterator<S>(tree: tree)
        }
    }

    extension __TreeKeyedOrder.Level.Sequence: Swift.Sendable where S: Swift.Sendable {}
#endif
