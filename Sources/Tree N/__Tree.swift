#if Sequence
    public import Index
    public import Tree

    extension __Tree where S: ~Copyable {

        @inlinable
        public init<Element: ~Copyable, let n: Int>() where S == __TreeColumn.N<Element, n> {
            self.init(storage: __TreeColumn.N<Element, n>())
        }

        @inlinable
        public init<Element: ~Copyable, let n: Int>(
            minimumCapacity: Index::Index<Element>.Count
        ) throws(__TreePosition.Error) where S == __TreeColumn.N<Element, n> {
            self.init(storage: try __TreeColumn.N<Element, n>(minimumCapacity: minimumCapacity))
        }

        @inlinable
        public init<Element, let n: Int>() where S == __TreeColumn.N<Element, n> {
            self.init(storage: __TreeColumn.N<Element, n>())
        }

        @inlinable
        public init<Element, let n: Int>(
            minimumCapacity: Index::Index<Element>.Count
        ) throws(__TreePosition.Error) where S == __TreeColumn.N<Element, n> {
            self.init(storage: try __TreeColumn.N<Element, n>(minimumCapacity: minimumCapacity))
        }
    }
#endif
