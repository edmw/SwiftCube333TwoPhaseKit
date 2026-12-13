// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct ThreadSafetyTests {

    // MARK: - Parallel Search

    /// Solves the same scramble concurrently on a shared `Solver`
    /// instance. The search is deterministic, so every thread must
    /// return the same, correct solution.
    @Test func testParallelSearchOnSharedSolverInstance() async {
        let faceletString = "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL"
        let expectedSolution = "R2 U2 B2 L2 F2 U' L2 R2 B2 R2 D B2 F L' F U2 F' R' D' L2 R'"
        let solver = Solver()
        let taskCount = 8

        let results = await withTaskGroup(of: SolverSearchResult?.self) { group in
            for _ in 0..<taskCount {
                group.addTask {
                    try? solver.search(
                        faceletString: faceletString,
                        maxDepth: 21,
                        probeMax: 100_000_000,
                        probeMin: 0,
                        options: []
                    )
                }
            }
            var collected: [SolverSearchResult?] = []
            for await result in group {
                collected.append(result)
            }
            return collected
        }

        let expected = SolverSearchResult.success(solution: expectedSolution, duration: nil)
        #expect(results.count == taskCount)
        for result in results {
            #expect(result == expected)
        }
    }

    /// Solves two different scrambles concurrently. Every search must
    /// succeed with its known solution.
    @Test func testParallelSearchWithDifferentScrambles() async {
        let scrambles: [(faceletString: String, solution: String)] = [
            (
                "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL",
                "R2 U2 B2 L2 F2 U' L2 R2 B2 R2 D B2 F L' F U2 F' R' D' L2 R'"
            ),
            (
                "DLBLUFFBDBUURRDRLUUULRFBLRDBDBFDBDLLLDRDLURRURFFBBFFUF",
                "F' L' F R2 D' F R' F2 B R' L2 U' R2 F2 D2 R2 U2 R2 D' F2 U"
            ),
        ]
        let solver = Solver()
        let taskCount = 6

        let results = await withTaskGroup(of: (Int, SolverSearchResult?).self) { group in
            for index in 0..<taskCount {
                group.addTask {
                    let scramble = scrambles[index % scrambles.count]
                    let result = try? solver.search(
                        faceletString: scramble.faceletString,
                        maxDepth: 21,
                        probeMax: 100_000_000,
                        probeMin: 0,
                        options: []
                    )
                    return (index, result)
                }
            }
            var collected: [(Int, SolverSearchResult?)] = []
            for await entry in group {
                collected.append(entry)
            }
            return collected
        }

        for (index, result) in results {
            let scramble = scrambles[index % scrambles.count]
            #expect(result == .success(solution: scramble.solution, duration: nil))
        }
    }

    // MARK: - First Access Race

    /// Hammers the four shared table singletons from many threads at the
    /// same time. This test is designed to be run in a fresh process (see
    /// `testFirstAccessRaceInFreshProcess`) so that the first access is a
    /// genuine race: the Swift runtime must initialize each `static let`
    /// exactly once. Any corruption would crash the process or produce
    /// wrong results, which the end-to-end search below would catch.
    @Test func testConcurrentFirstAccessToSharedTables() {
        DispatchQueue.concurrentPerform(iterations: 64) { _ in
            _ = CoordCubeData.shared
            _ = CubieCubeData.shared
            _ = RawIndexMappings.shared
            _ = SymmetryTransformationTables.shared
        }

        // End-to-end check: the tables must be intact after the race.
        let solver = Solver()
        let result = try? solver.search(
            faceletString: "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL",
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: []
        )
        let expected = SolverSearchResult.success(
            solution: "R2 U2 B2 L2 F2 U' L2 R2 B2 R2 D B2 F L' F U2 F' R' D' L2 R'",
            duration: nil
        )
        #expect(result == expected)
    }

#if !os(macOS)
    /// Re-runs `testConcurrentFirstAccessToSharedTables` in a fresh
    /// process. In the current process the tables are already
    /// initialized by earlier tests, so only a fresh process can turn
    /// the first access into a genuine race.
    ///
    /// Not available on macOS: the re-run relies on
    /// `CommandLine.arguments[0]` being a standalone test executable
    /// with swift-testing's entry point. On macOS the tests run from an
    /// `.xctest` bundle via the xctest harness, so there is no
    /// re-runnable executable; the in-process race is still covered by
    /// `testConcurrentFirstAccessToSharedTables`.
    @Test func testFirstAccessRaceInFreshProcess() throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        process.arguments = [
            "--testing-library",
            "swift-testing",
            "--filter",
            "ThreadSafetyTests/testConcurrentFirstAccessToSharedTables",
        ]
        let outputPipe = Pipe()
        process.standardOutput = outputPipe
        process.standardError = outputPipe

        try process.run()
        let outputData = outputPipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        let output = String(data: outputData, encoding: .utf8) ?? ""
        if process.terminationStatus != 0 {
            Issue.record(
                "Subprocess failed with status \(process.terminationStatus):\n\(output)"
            )
        } else {
            // Guard against a filter typo that would run zero tests and
            // silently pass.
            #expect(output.contains("1 test"))
        }
    }
#endif

}
