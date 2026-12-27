// UNFROZEN: the ways a tree operation fails; more can come.
public enum __TreeError: Swift::Error, Sendable, Equatable {

    case invalidPosition

    case rootOccupied

    case slotOccupied

    case childIndexOutOfBounds

    case cannotRemoveNonLeaf

    case invalidCapacity
}
