// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum MovePruning {
    static let udMovementToStandard: [Move] = [
        Move.Ux1, Move.Ux2, Move.Ux3,
        Move.Rx2, Move.Fx2,
        Move.Dx1, Move.Dx2, Move.Dx3,
        Move.Lx2, Move.Bx2,
        Move.Rx1, Move.Rx3,
        Move.Fx1, Move.Fx3,
        Move.Lx1, Move.Lx3,
        Move.Bx1, Move.Bx3,
    ]

    static subscript(mapToStandardFromUDMove move: Move) -> Move {
        Self.udMovementToStandard[move.index]
    }

    static subscript(mapToStandardFromUDMoveIndex index: Int) -> Move {
        Self.udMovementToStandard[index]
    }

    static let standardToUDMovement: [Move] = [
        Move.Ux1, Move.Ux2, Move.Ux3,
        Move.Dx2, Move.Rx1, Move.Dx3,
        Move.Lx1, Move.Rx2, Move.Lx2,
        Move.Rx3, Move.Fx1, Move.Fx2,
        Move.Lx3, Move.Fx3, Move.Bx1,
        Move.Bx2, Move.Dx1, Move.Bx3,
    ]

    static subscript(mapFromStandardToUDMove move: Move) -> Move {
        Self.standardToUDMovement[move.index]
    }

    static subscript(mapFromStandardIndexToUDMove index: Int) -> Move {
        Self.standardToUDMovement[index]
    }

    static let udMovementProhibitions: [Int] = [7, 7, 7, 8, 16, 231, 231, 231, 264, 528, 0]

    static let urfMap: [[Move]] = [
        [
            .Ux1, .Ux2, .Ux3, .Rx1, .Rx2, .Rx3, .Fx1, .Fx2, .Fx3,
            .Dx1, .Dx2, .Dx3, .Lx1, .Lx2, .Lx3, .Bx1, .Bx2, .Bx3,
        ],
        [
            .Fx1, .Fx2, .Fx3, .Ux1, .Ux2, .Ux3, .Rx1, .Rx2, .Rx3,
            .Bx1, .Bx2, .Bx3, .Dx1, .Dx2, .Dx3, .Lx1, .Lx2, .Lx3,
        ],
        [
            .Rx1, .Rx2, .Rx3, .Fx1, .Fx2, .Fx3, .Ux1, .Ux2, .Ux3,
            .Lx1, .Lx2, .Lx3, .Bx1, .Bx2, .Bx3, .Dx1, .Dx2, .Dx3,
        ],
        [
            .Ux3, .Ux2, .Ux1, .Rx3, .Rx2, .Rx1, .Fx3, .Fx2, .Fx1,
            .Dx3, .Dx2, .Dx1, .Lx3, .Lx2, .Lx1, .Bx3, .Bx2, .Bx1,
        ],
        [
            .Fx3, .Fx2, .Fx1, .Ux3, .Ux2, .Ux1, .Rx3, .Rx2, .Rx1,
            .Bx3, .Bx2, .Bx1, .Dx3, .Dx2, .Dx1, .Lx3, .Lx2, .Lx1,
        ],
        [
            .Rx3, .Rx2, .Rx1, .Fx3, .Fx2, .Fx1, .Ux3, .Ux2, .Ux1,
            .Lx3, .Lx2, .Lx1, .Bx3, .Bx2, .Bx1, .Dx3, .Dx2, .Dx1,
        ],
    ]

    static subscript(mapURFWithOrientation orientation: Int, andMove move: Move) -> Move {
        urfMap[orientation][move.index]
    }

    static subscript(mapURFWithOrientation orientation: Int, andMoveIndex index: Int) -> Move {
        urfMap[orientation][index]
    }
}
