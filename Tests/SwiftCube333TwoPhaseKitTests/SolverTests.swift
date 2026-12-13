// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct SolverTests {

    /// `installTables()` pre-generates the coordinate and pruning tables, so
    /// the first `search` does not pay the one-time generation cost. This
    /// test calls `installTables()` up front and verifies that a subsequent
    /// search still returns the correct solution.
    ///
    /// Note: the tables are process-wide singletons, so in a full test run
    /// earlier tests may already have generated them and `installTables()`
    /// is a no-op here. The test still verifies the public API end to end
    /// (it exists, does not crash, and search works afterwards); the genuine
    /// first-access generation path is covered by
    /// `ThreadSafetyTests.testConcurrentFirstAccessToSharedTables`.
    @Test func testInstallTablesThenSearch() throws {
        Solver.installTables()
        let solver = Solver()
        let solution = try solver.search(
            faceletString: "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL",
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: []
        )
        #expect(solution == .success(
            solution: "R2 U2 B2 L2 F2 U' L2 R2 B2 R2 D B2 F L' F U2 F' R' D' L2 R'",
            duration: nil
        ))
    }
}
