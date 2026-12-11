#if Dictionary
    public import Iterator
    public import Stack
    public import Storage
    public import Store
    public import Tree

    extension __TreeKeyedOrder.Pre {

        // UNFROZEN: traversal state; how it holds pending nodes can change.
        public struct Iterator<S: __TreeKeyedStorage>: ~Copyable, Iterator::Iterator.`Protocol`
        where S.Element: Copyable {
            @usableFromInline
            let tree: __Tree<S>

            @usableFromInline
            var pending: Stack<Store.Generational.Handle>

            @usableFromInline
            init(tree: __Tree<S>) {
                self.tree = tree
                self.pending = Stack<Store.Generational.Handle>()
                if let rootHandle = tree._rootHandle {
                    self.pending.push(rootHandle)
                }
            }
        }
    }

    extension __TreeKeyedOrder.Pre.Iterator {

        @inlinable
        public mutating func next() -> S.Element? {
            guard let handle = pending.pop() else { return nil }

            let value = tree._value(of: handle)

            let children = tree._children(of: handle)
            (0..<children.count).reversed().forEach { i in
                pending.push(children[i].handle)
            }

            return value
        }
    }
#endif
