#if Sequence
    extension InlineArray {

        @inlinable
        subscript(_ address: __TreeNChildSlot<count>) -> Element {
            get { self[address.index] }
            set { self[address.index] = newValue }
        }
    }
#endif
