#if Dictionary
    public import Buffer
    public import Buffer_Linear
    public import Dictionary
    public import Dictionary_Ordered
    public import Hash_Table_Indexed
    public import Hash_Table
    public import Memory
    public import Buffer_Sharing
    public import Storage
    public import Store

    @usableFromInline
    struct __TreeKeyedLinks<Key: Swift::Hashable> {

        @usableFromInline var children: Children

        @usableFromInline var parentKey: Key?

        @inlinable
        package init() {
            self.children = Children()
            self.parentKey = nil
        }
    }

    extension __TreeKeyedLinks {

        @usableFromInline
        typealias Children = __DictionaryOrdered<
            Buffer<Hash.Indexed<Buffer<Storage<Memory.Allocator<Memory.Heap>>.Contiguous<__DictionaryEntry<Key, Store.Generational.Handle>>>.Linear>>.Shared
        >
    }

    extension __TreeKeyedLinks: Sendable where Key: Sendable {}
#endif
