#if Sequence
    public import Iterator
    public import Stack
    public import Storage
    public import Store
    public import Tree

    extension __TreeNOrder.Pre {
        // UNFROZEN: traversal state; how it holds pending nodes can change.
        public struct Iterator<S: __TreeNStorage>: ~Copyable, Iterator::Iterator.`Protocol`
        where S.Element: Copyable {
            @usableFromInline
            let tree: __Tree<S>

            @usableFromInline
            var pending: Stack<Store.Generational.Handle>

            @inlinable
            init(tree: __Tree<S>) {
                self.tree = tree
                self.pending = Stack<Store.Generational.Handle>()
                if let rootHandle = tree._rootHandle {
                    self.pending.push(rootHandle)
                }
            }
        }
    }

    extension __TreeNOrder.Pre.Iterator {
        @inlinable
        public mutating func next() -> S.Element? {
            guard let handle = pending.pop() else { return nil }

            let value = tree._value(of: handle)

            let children = tree._childHandles(of: handle)
            for child in children.reversed() {
                pending.push(child)
            }

            return value
        }
    }

    extension __TreeNOrder.Pre.Iterator: Swift.Sendable where S: Swift.Sendable {}
#endif
