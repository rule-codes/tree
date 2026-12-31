#if Dictionary
    public import Buffer
    public import Buffer_Ring
    public import Iterator
    public import Memory
    public import Buffer_Sharing
    public import Queue
    public import Storage
    public import Store
    public import Tree

    extension __TreeKeyedOrder.Level {

        // UNFROZEN: traversal state; how it holds pending nodes can change.
        public struct Iterator<S: __TreeKeyedStorage>: Iterator::Iterator.`Protocol`
        where S.Element: Copyable {
            @usableFromInline
            let tree: __Tree<S>

            @usableFromInline
            var pending:
                __Queue<
                    Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Store.Generational.Handle>>.Ring>.Shared
                >

            @inlinable
            init(tree: __Tree<S>) {
                self.tree = tree
                self.pending = __Queue<
                    Buffer<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Store.Generational.Handle>>.Ring>.Shared
                >()

                if let rootHandle = tree._rootHandle {
                    pending.enqueue(rootHandle)
                }
            }
        }
    }

    extension __TreeKeyedOrder.Level.Iterator {

        @inlinable
        public mutating func next() -> S.Element? {
            guard let handle = pending.dequeue() else { return nil }

            let tree = tree
            tree._forEachChild(at: handle) { pending.enqueue($0) }
            return tree._value(of: handle)
        }
    }

    extension __TreeKeyedOrder.Level.Iterator: Swift.Sendable where S: Swift.Sendable {}
#endif
