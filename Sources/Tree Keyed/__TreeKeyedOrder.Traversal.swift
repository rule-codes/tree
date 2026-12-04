#if Dictionary
    public import Tree

    extension __TreeKeyedOrder {

        @frozen
        public struct Traversal<S: __TreeKeyedStorage> {
            @usableFromInline
            let tree: __Tree<S>

            @usableFromInline
            init(tree: __Tree<S>) { self.tree = tree }
        }
    }

    extension __TreeKeyedOrder.Traversal where S.Element: Copyable {

        public var pre: __TreeKeyedOrder.Pre.Sequence<S> {
            __TreeKeyedOrder.Pre.Sequence<S>(tree: tree)
        }

        public var post: __TreeKeyedOrder.Post.Sequence<S> {
            __TreeKeyedOrder.Post.Sequence<S>(tree: tree)
        }

        public var level: __TreeKeyedOrder.Level.Sequence<S> {
            __TreeKeyedOrder.Level.Sequence<S>(tree: tree)
        }
    }
#endif
