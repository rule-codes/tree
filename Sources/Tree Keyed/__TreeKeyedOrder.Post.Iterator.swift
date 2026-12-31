#if Dictionary
    public import Iterator
    public import Stack
    public import Storage
    public import Store
    public import Tree

    extension __TreeKeyedOrder.Post {

        // UNFROZEN: traversal state; how it holds pending nodes can change.
        public struct Iterator<S: __TreeKeyedStorage>: ~Copyable, Iterator::Iterator.`Protocol`
        where S.Element: Copyable {
            @usableFromInline
            let tree: __Tree<S>

            @usableFromInline
            var output: Stack<Store.Generational.Handle>

            @inlinable
            init(tree: __Tree<S>) {
                self.tree = tree
                self.output = Stack<Store.Generational.Handle>()

                var pending = Stack<Store.Generational.Handle>()
                if let rootHandle = tree._rootHandle {
                    pending.push(rootHandle)
                }

                while let handle = pending.pop() {
                    output.push(handle)

                    for (_, child) in tree._children(of: handle) {
                        pending.push(child)
                    }
                }
            }
        }
    }

    extension __TreeKeyedOrder.Post.Iterator {

        @inlinable
        public mutating func next() -> S.Element? {
            guard let handle = output.pop() else { return nil }
            return tree._value(of: handle)
        }
    }

    extension __TreeKeyedOrder.Post.Iterator: Swift.Sendable where S: Swift.Sendable {}
#endif
