#if Sequence
    public import Index
    public import Tree

    extension __TreeNNested {

        @resultBuilder
        public enum Builder {

            @inlinable
            public static func buildExpression(_ expression: Node) -> [Node] {
                [expression]
            }

            @inlinable
            public static func buildExpression(_ expression: [Node]) -> [Node] {
                expression
            }

            @inlinable
            public static func buildExpression(_ expression: Node?) -> [Node] {
                expression.map { [$0] } ?? []
            }

            @inlinable
            public static func buildPartialBlock(first: [Node]) -> [Node] {
                first
            }

            @inlinable
            public static func buildPartialBlock(
                accumulated: [Node],
                next: [Node]
            ) -> [Node] {
                accumulated + next
            }

            @inlinable
            public static func buildBlock() -> [Node] {
                []
            }

            @inlinable
            public static func buildOptional(_ component: [Node]?) -> [Node] {
                component ?? []
            }

            @inlinable
            public static func buildEither(first: [Node]) -> [Node] {
                first
            }

            @inlinable
            public static func buildEither(second: [Node]) -> [Node] {
                second
            }

            @inlinable
            public static func buildArray(_ components: [[Node]]) -> [Node] {
                components.flatMap { $0 }
            }
        }
    }

    extension __Tree where S: ~Copyable {

        @inlinable
        @_disfavoredOverload
        public init<Element>(
            @__TreeNNested<Element>.Builder _ builder: () -> [__TreeNNested<Element>.Node]
        ) throws(Position.Error) where S == __TreeColumn.N<Element, 2> {
            self.init()
            for root in builder() {
                try _insert(root, at: .root)
            }
        }

        @inlinable
        package mutating func _insert<Element>(
            _ node: __TreeNNested<Element>.Node,
            at position: __TreeInsertPosition<__TreeNChildSlot<2>>
        ) throws(Position.Error) where S == __TreeColumn.N<Element, 2> {
            let parent = try insert(node.element, at: position)
            for (offset, child) in node.children.enumerated() {
                let index = Index<__TreeNChildSlot<2>>(Ordinal(UInt(bitPattern: offset)))
                guard let address = __TreeNChildSlot<2>(index) else { throw .childIndexOutOfBounds }
                try _insert(child, at: .child(of: parent, at: address))
            }
        }
    }
#endif
