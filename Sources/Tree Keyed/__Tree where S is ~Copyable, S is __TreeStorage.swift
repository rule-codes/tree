#if Dictionary
    public import Tree

    extension __Tree where S: ~Copyable, S: __TreeStorage {

        public typealias Keyed<Key: Swift::Hashable> = __Tree<__TreeColumn.Keyed<S.Element, Key>>
    }
#endif
