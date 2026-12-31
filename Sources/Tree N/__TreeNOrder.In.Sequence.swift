#if Sequence
    public import Iterator
    public import Sequence
    public import Tree

    extension __TreeNOrder.In {

        @frozen
        public struct Sequence<S: __TreeNStorage> where S.Address == __TreeNChildSlot<2> {
            @usableFromInline
            let tree: __Tree<S>

            @inlinable
            init(tree: __Tree<S>) { self.tree = tree }
        }
    }

    extension __TreeNOrder.In.Sequence: Iterable where S.Element: Copyable {

        @_implements(Iterable,Iterator)
        public typealias IterableIterator =
            Iterator::Iterator.Materializing<__TreeNOrder.In.Iterator<S>>

        @_lifetime(borrow self)
        @_implements(Iterable,makeIterator())
        @inlinable
        public borrowing func iterableMakeIterator()
            -> Iterator::Iterator.Materializing<__TreeNOrder.In.Iterator<S>>
        {
            Iterator::Iterator.Materializing(__TreeNOrder.In.Iterator<S>(tree: tree))
        }
    }

    extension __TreeNOrder.In.Sequence: Sequenceable where S.Element: Copyable {

        @_implements(Sequenceable,Iterator)
        public typealias SequenceableIterator = __TreeNOrder.In.Iterator<S>

        @inlinable
        public consuming func makeIterator() -> __TreeNOrder.In.Iterator<S> {
            __TreeNOrder.In.Iterator<S>(tree: tree)
        }
    }

    extension __TreeNOrder.In.Sequence: Swift.Sendable where S: Swift.Sendable {}
#endif
