#if Sequence
    public import Tree

    extension __TreeNOrder {

        @frozen
        public struct Traversal<S: __TreeNStorage> {
            @usableFromInline
            let tree: __Tree<S>

            @inlinable
            init(tree: __Tree<S>) { self.tree = tree }
        }
    }

    extension __TreeNOrder.Traversal where S.Element: Copyable {

        @inlinable
        public var pre: __TreeNOrder.Pre.Sequence<S> {
            __TreeNOrder.Pre.Sequence<S>(tree: tree)
        }

        @inlinable
        public var post: __TreeNOrder.Post.Sequence<S> {
            __TreeNOrder.Post.Sequence<S>(tree: tree)
        }

        @inlinable
        public var level: __TreeNOrder.Level.Sequence<S> {
            __TreeNOrder.Level.Sequence<S>(tree: tree)
        }
    }

    extension __TreeNOrder.Traversal where S.Element: Copyable, S.Address == __TreeNChildSlot<2> {

        @inlinable
        public var `in`: __TreeNOrder.In.Sequence<S> {
            __TreeNOrder.In.Sequence<S>(tree: tree)
        }
    }

    extension __TreeNOrder.Traversal: Swift.Sendable where S: Swift.Sendable {}
#endif
