// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Testing

@testable import SwiftCube333TwoPhaseKit

// Shared helpers for tests that verify solver solutions by applying the
// returned moves to a cube and checking the result. They live here so every
// test suite uses one definition instead of duplicating them.
//
// Applying a move `m` to a state `S` composes as `S ∘ M_m` (the state first,
// the move cube second); this is the convention the solver's own move
// application relies on and is pinned down by the golden-solution test.

/// The facelet string of a solved cube.
let solvedString = "UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB"

/// Maps the Singmaster face letter to the base index of its three moves.
private let faceBase: [Character: Int] = [
    "U": 0, "R": 3, "F": 6, "D": 9, "L": 12, "B": 15,
]

/// Parses a space-separated Singmaster solution string (e.g. `"R2 U' F"`)
/// into the corresponding moves. This also verifies the solver's notation
/// output, since the tokens are produced by `Move.description`.
func parseSolution(_ solution: String) -> [Move] {
    var moves: [Move] = []
    for token in solution.split(separator: " ") {
        guard let move = parsedMove(for: token) else {
            Issue.record("Unexpected move token: \(token)")
            continue
        }
        moves.append(move)
    }
    return moves
}

/// Maps a single Singmaster token (e.g. `"R2"`, `"U'"`) to its move.
private func parsedMove(for token: Substring) -> Move? {
    guard let face = token.first, let base = faceBase[face] else {
        return nil
    }
    let offset: Int
    if token.count == 1 {
        offset = 0
    } else if token.last == "2" {
        offset = 1
    } else if token.last == "'" {
        offset = 2
    } else {
        return nil
    }
    return Move(index: base + offset)
}

/// Applies the given moves to the cube, in order.
func applyMoves(_ moves: [Move], to cube: CubieCube) {
    for move in moves {
        let result = CubieCube()
        Math.cornerMultiply(cube, CubieCube[cubeMovement: move], into: result)
        Math.edgeMultiply(cube, CubieCube[cubeMovement: move], into: result)
        cube.copy(from: result)
    }
}
