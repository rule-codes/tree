#if Dictionary
    public import Tree

    @frozen public enum __TreeKeyedInsert<Key: Swift::Hashable> {
    }

    extension __TreeKeyedInsert {
        public typealias Position = __TreeKeyedInsertPosition<Key>
    }

    extension __Tree where S: __TreeKeyedStorage {
        public typealias Insert = __TreeKeyedInsert<S.Address>
    }

#endif
