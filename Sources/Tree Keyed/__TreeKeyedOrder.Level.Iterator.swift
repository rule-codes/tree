#if Dictionary
    public import Buffer
    public import Buffer_Ring_Primitive
    public import Iterator
    public import Memory
    public import Memory_Allocator
    public import Ownership_Shared_Primitive
    public import Queue
    public import Storage
    public import Store
    public import Tree

    extension __TreeKeyedOrder.Level {

        public struct Iterator<S: __TreeKeyedStorage>: Iterator::Iterator.`Protocol`
        where S.Element: Copyable {
            @usableFromInline
            let tree: __Tree<S>

            @usableFromInline
            var pending:
                __Queue<
                    Ownership.Shared<Store.Generational.Handle, Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Store.Generational.Handle>>.Ring>
                >

            @usableFromInline
            init(tree: __Tree<S>) {
                self.tree = tree
                self.pending = __Queue<
                    Ownership.Shared<Store.Generational.Handle, Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<Store.Generational.Handle>>.Ring>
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

            let value = tree._value(of: handle)

            for (_, child) in tree._children(of: handle) {
                pending.enqueue(child)
            }

            return value
        }
    }
#endif
