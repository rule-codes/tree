#if Sequence
    public import Iterator
    public import Sequence
    public import Tree

    extension __TreeNOrder.Pre {

        @frozen
        public struct Sequence<S: __TreeNStorage> {
            @usableFromInline
            let tree: __Tree<S>

            @inlinable
            init(tree: __Tree<S>) { self.tree = tree }
        }
    }

    extension __TreeNOrder.Pre.Sequence: Iterable where S.Element: Copyable {

        @_implements(Iterable,Iterator)
        public typealias IterableIterator =
            Iterator::Iterator.Materializing<__TreeNOrder.Pre.Iterator<S>>

        @_lifetime(borrow self)
        @_implements(Iterable,makeIterator())
        @inlinable
        public borrowing func iterableMakeIterator()
            -> Iterator::Iterator.Materializing<__TreeNOrder.Pre.Iterator<S>>
        {
            Iterator::Iterator.Materializing(__TreeNOrder.Pre.Iterator<S>(tree: tree))
        }
    }

    extension __TreeNOrder.Pre.Sequence: Sequenceable where S.Element: Copyable {

        @_implements(Sequenceable,Iterator)
        public typealias SequenceableIterator = __TreeNOrder.Pre.Iterator<S>

        @inlinable
        public consuming func makeIterator() -> __TreeNOrder.Pre.Iterator<S> {
            __TreeNOrder.Pre.Iterator<S>(tree: tree)
        }
    }

    extension __TreeNOrder.Pre.Sequence: Swift.Sendable where S: Swift.Sendable {}
#endif
