#if Sequence
    public import Tree

    extension __Tree where S: ~Copyable, S: __TreeStorage {

        public typealias N<let n: Int> = __Tree<__TreeColumn.N<S.Element, n>>

        public typealias Binary = __Tree<__TreeColumn.N<S.Element, 2>>
    }
#endif
