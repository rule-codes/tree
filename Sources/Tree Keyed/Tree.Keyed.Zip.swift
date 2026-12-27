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

        guard let lhsRoot = lhs._rootHandle, let rhsRoot = rhs._rootHandle,
            let lhsValue = lhs._value(of: lhsRoot), let rhsValue = rhs._value(of: rhsRoot)
        else { return result }

        let rootDest = result._insertNode((lhsValue, rhsValue), parent: nil)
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
                guard let rhsChild = rhs._childHandle(of: rhsHandle, key: key),
                    let lhsValue = lhs._value(of: lhsChild), let rhsValue = rhs._value(of: rhsChild)
                else { continue }

                let childDest = result._insertChild((lhsValue, rhsValue), of: destParentHandle, at: key)
                pending.push((lhsChild, rhsChild, childDest))
            }
        }

        return result
    }
#endif
