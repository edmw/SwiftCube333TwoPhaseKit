// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct MovePruningTests {

    @Test func testUDMovementToStandard() {
        let values = [0, 1, 2, 4, 7, 9, 10, 11, 13, 16, 3, 5, 6, 8, 12, 14, 15, 17]
        #expect(MovePruning.udMovementToStandard.map { $0.index } == values)
    }

    @Test func testStandardToUDMovement() {
        var values = [Int](repeating: -1, count: 18)
        // This is the computation rule for the static values. Instead of
        // calculating the values at runtime, we provide them statically
        // and test here whether they conform to the computation rule.
        for i in 0..<18 {
            values[MovePruning[mapToStandardFromUDMoveIndex: i].index] = i
        }
        #expect(MovePruning.standardToUDMovement.map { $0.index } == values)
    }

    @Test func testUDMovementProhibitions() {
        // This is the computation rule for the static values. Instead of
        // calculating the values at runtime, we provide them statically
        // and test here whether they conform to the computation rule.
        var values = [Int](repeating: -1, count: 11)
        for i in 0..<10 {
            let ix = MovePruning[mapToStandardFromUDMoveIndex: i].index / 3
            values[i] = 0
            for j in 0..<10 {
                let jx = MovePruning[mapToStandardFromUDMoveIndex: j].index / 3
                let bit = ((ix == jx) || ((ix % 3 == jx % 3) && (ix >= jx))) ? 1 : 0
                values[i] |= bit << j
            }
        }
        values[10] = 0
        #expect(MovePruning.udMovementProhibitions == values)
    }

    @Test func testURFMap() {
        let values: [[Int]] = [
            [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17],  // standard
            [6, 7, 8, 0, 1, 2, 3, 4, 5, 15, 16, 17, 9, 10, 11, 12, 13, 14],  // x-rotation (120°)
            [3, 4, 5, 6, 7, 8, 0, 1, 2, 12, 13, 14, 15, 16, 17, 9, 10, 11],  // x²-rotation (240°)
            [2, 1, 0, 5, 4, 3, 8, 7, 6, 11, 10, 9, 14, 13, 12, 17, 16, 15],  // y-rotation
            [8, 7, 6, 2, 1, 0, 5, 4, 3, 17, 16, 15, 11, 10, 9, 14, 13, 12],  // xy-rotation
            [5, 4, 3, 8, 7, 6, 2, 1, 0, 14, 13, 12, 17, 16, 15, 11, 10, 9],  // x²y-rotation
        ]
        for (i, moves) in MovePruning.urfMap.enumerated() {
            for (j, move) in moves.enumerated() {
                #expect(move.index == values[i][j])
            }
        }
    }

}
