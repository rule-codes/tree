#if Dictionary
    public import Stack
    public import Storage
    public import Store

    @inlinable
    public func zip<Key: Swift::Hashable, A: Copyable, B: Copyable>(
        _ lhs: __Tree<__TreeColumn.Keyed<A, Key>>,
        _ rhs: __Tree<__TreeColumn.Keyed<B, Key>>
    ) -> __Tree<__TreeColumn.Keyed<(A, B), Key>> {
        var result = __Tree<__TreeColumn.Keyed<(A, B), Key>>()

        guard let lhsRoot = lhs._rootHandle, let rhsRoot = rhs._rootHandle else {
            return result
        }

        let rootDest = result._insertNode(
            (lhs._value(of: lhsRoot), rhs._value(of: rhsRoot)),
            parent: nil
        )
        result._rootHandle = rootDest

        var pending = Stack<
            (
                lhsHandle: Store.Generational.Handle,
                rhsHandle: Store.Generational.Handle,
                destParent: Store.Generational.Handle
            )
        >()
        pending.push((lhsRoot, rhsRoot, rootDest))

        while let (lhsHandle, rhsHandle, destParentHandle) = pending.pop() {

            for (key, lhsChild) in lhs._children(of: lhsHandle) {
                guard let rhsChild = rhs._childHandle(of: rhsHandle, key: key) else { continue }

                let childDest = result._insertNode(
                    (lhs._value(of: lhsChild), rhs._value(of: rhsChild)),
                    parent: destParentHandle
                )
                result._linkChild(childDest, to: destParentHandle, at: key)

                pending.push((lhsChild, rhsChild, childDest))
            }
        }

        return result
    }
#endif
