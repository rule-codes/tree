@frozen
public enum __TreeError: Swift::Error, Sendable, Equatable {

    case invalidPosition

    case rootOccupied

    case slotOccupied

    case childIndexOutOfBounds

    case cannotRemoveNonLeaf
}
