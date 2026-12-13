// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Testing

@testable import SwiftCube333TwoPhaseKit

/// End-to-end test for the superflip, the hardest known cube position. Solves
/// it and verifies the returned solution actually solves the cube by applying
/// the moves to the scramble.
@Suite struct SuperflipTests {

    private let superflipString = "UBULURUFURURFRBRDRFUFLFRFDFDFDLDRDBDLULBLFLDLBUBRBLBDB"

    // MARK: Tests

    @Test func testSolveSuperflip() throws {
        let solver = Solver()
        let result = try solver.search(
            faceletString: superflipString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: []
        )
        guard case let .success(solution, _) = result else {
            Issue.record("Expected a solution for the superflip")
            return
        }
        let cube = try CubieCube.from(superflipString)
        applyMoves(parseSolution(solution), to: cube)
        #expect(cube.toFaceletString() == solvedString, "Solution did not solve the superflip")
    }
}
