#if Sequence
    public import Property
    public import Stack
    public import Tree

    extension Property::Property.Borrow
    where Base: __TreeProtocol & ~Copyable, Tag == __TreeForEach, Base.Address == __TreeNChildSlot<2> {

        @inlinable
        public func `in`(_ body: (borrowing Base.Element) -> Void) {
            var pending = Stack<__TreePosition>()
            var current = base.value.root

            while true {

                while let c = current {
                    pending.push(c)
                    current = base.value._child(of: c, at: .left)
                }

                guard let c = pending.pop() else { return }
                if let handle = base.value._liveHandle(c) {
                    _ = base.value._withElement(at: handle) { body($0) }
                }
                current = base.value._child(of: c, at: .right)
            }
        }
    }
#endif
