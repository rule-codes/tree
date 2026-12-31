#if Sequence
    public import Iterator
    public import Sequence
    public import Tree

    extension __TreeNOrder.Level {

        @frozen
        public struct Sequence<S: __TreeNStorage> {
            @usableFromInline
            let tree: __Tree<S>

            @inlinable
            init(tree: __Tree<S>) { self.tree = tree }
        }
    }

    extension __TreeNOrder.Level.Sequence: Iterable where S.Element: Copyable {

        @_implements(Iterable,Iterator)
        public typealias IterableIterator =
            Iterator::Iterator.Materializing<__TreeNOrder.Level.Iterator<S>>

        @_lifetime(borrow self)
        @_implements(Iterable,makeIterator())
        @inlinable
        public borrowing func iterableMakeIterator()
            -> Iterator::Iterator.Materializing<__TreeNOrder.Level.Iterator<S>>
        {
            Iterator::Iterator.Materializing(__TreeNOrder.Level.Iterator<S>(tree: tree))
        }
    }

    extension __TreeNOrder.Level.Sequence: Sequenceable where S.Element: Copyable {

        @_implements(Sequenceable,Iterator)
        public typealias SequenceableIterator = __TreeNOrder.Level.Iterator<S>

        @inlinable
        public consuming func makeIterator() -> __TreeNOrder.Level.Iterator<S> {
            __TreeNOrder.Level.Iterator<S>(tree: tree)
        }
    }

    extension __TreeNOrder.Level.Sequence: Swift.Sendable where S: Swift.Sendable {}
#endif
