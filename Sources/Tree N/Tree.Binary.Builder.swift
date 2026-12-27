#if Sequence
    public import Store
    public import Tree

    @resultBuilder
    public enum __TreeNBuilder<Element> {

        @inlinable
        public static func buildExpression(_ expression: Element) -> [Element] {
            [expression]
        }

        @inlinable
        public static func buildExpression(_ expression: [Element]) -> [Element] {
            expression
        }

        @inlinable
        public static func buildExpression<S: Swift::Sequence>(_ expression: S) -> [Element]
        where S.Element == Element {
            Array(expression)
        }

        @inlinable
        public static func buildExpression(_ expression: Element?) -> [Element] {
            expression.map { [$0] } ?? []
        }

        @inlinable
        public static func buildPartialBlock(first: [Element]) -> [Element] {
            first
        }

        @inlinable
        public static func buildPartialBlock(
            accumulated: consuming [Element],
            next: [Element]
        ) -> [Element] {
            accumulated.append(contentsOf: next)
            return accumulated
        }

        @inlinable
        public static func buildBlock() -> [Element] {
            []
        }

        @inlinable
        public static func buildOptional(_ component: [Element]?) -> [Element] {
            component ?? []
        }

        @inlinable
        public static func buildEither(first: [Element]) -> [Element] {
            first
        }

        @inlinable
        public static func buildEither(second: [Element]) -> [Element] {
            second
        }

        @inlinable
        public static func buildArray(_ components: [[Element]]) -> [Element] {
            components.flatMap { $0 }
        }
    }

    extension __Tree where S: __TreeNStorage, S.Address == __TreeNChildSlot<2>, S.Element: Copyable {

        public typealias Builder = __TreeNBuilder<S.Element>
    }

    extension __Tree where S: ~Copyable {

        @inlinable
        public init<Element>(
            @__TreeNBuilder<Element> _ builder: () -> [Element]
        ) where S == __TreeColumn.N<Element, 2> {
            self.init()
            var elements = builder().makeIterator()
            guard let first = elements.next() else { return }

            let root = storage._insertNode(first, parent: nil)
            storage._rootHandle = root

            var parents = [root]
            while true {
                var children: [Store.Generational.Handle] = []
                for parent in parents {
                    guard let left = elements.next() else { return }
                    children.append(_insertChild(left, of: parent, at: .left))
                    guard let right = elements.next() else { return }
                    children.append(_insertChild(right, of: parent, at: .right))
                }
                parents = children
            }
        }

        @inlinable
        package mutating func _insertChild<Element>(
            _ element: consuming Element,
            of parent: Store.Generational.Handle,
            at address: __TreeNChildSlot<2>
        ) -> Store.Generational.Handle where S == __TreeColumn.N<Element, 2> {
            let child = storage._insertNode(element, parent: parent)
            storage._linkChild(child, to: parent, at: address)
            return child
        }
    }
#endif
