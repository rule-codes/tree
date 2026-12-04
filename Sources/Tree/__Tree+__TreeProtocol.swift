extension __Tree: __TreeProtocol where S: __TreeStorage & ~Copyable {

    public typealias Error = S.Error
}
