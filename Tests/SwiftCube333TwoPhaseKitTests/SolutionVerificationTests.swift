// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

/// Verifies that the sequences returned by `Solver.search` actually solve the
/// cube they were computed for, by applying the moves to the cube state. The
/// shared helpers live in `SolutionTestSupport.swift`; the move-application
/// convention is pinned down by `testGoldenSolutionSolvesScramble`.
@Suite struct SolutionVerificationTests {

    // MARK: Tests

    /// A known-good scramble/solution pair: applying the solution must solve
    /// the cube. Deterministic, and it anchors the move-application convention.
    @Test func testGoldenSolutionSolvesScramble() {
        let scramble = "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL"
        let solution = "R2 U2 B2 L2 F2 U' L2 R2 B2 R2 D B2 F L' F U2 F' R' D' L2 R'"

        let cube = try! CubieCube.from(scramble)
        applyMoves(parseSolution(solution), to: cube)

        #expect(cube.toFaceletString() == solvedString)
    }

    /// Random solvable states: search for a solution, apply it, and confirm the
    /// cube ends up solved. Exercises the full public API round trip.
    @Test func testRandomScrambleRoundTrips() {
        let solver = Solver()
        for _ in 0..<5 {
            let scramble = Random.faceletString()
            let result = try! solver.search(
                faceletString: scramble,
                maxDepth: 21,
                probeMax: 100_000_000,
                probeMin: 0,
                options: []
            )
            guard case let .success(solution, _) = result else {
                Issue.record("Expected a solution for \(scramble)")
                continue
            }
            let cube = try! CubieCube.from(scramble)
            applyMoves(parseSolution(solution), to: cube)
            #expect(cube.toFaceletString() == solvedString, "Solution did not solve \(scramble)")
        }
    }

    /// The inverse solution must turn the solved cube back into the original
    /// scramble (it is the reverse, move-inverted sequence of the solution).
    @Test func testInverseSolutionReproducesScramble() {
        let scramble = "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL"
        let solver = Solver()
        let result = try! solver.search(
            faceletString: scramble,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: [.generateInverseSolution]
        )
        guard case let .success(solution, _) = result else {
            Issue.record("Expected a solution")
            return
        }

        let cube = CubieCube()  // solved
        applyMoves(parseSolution(solution), to: cube)

        #expect(cube.toFaceletString() == scramble)
    }
}
