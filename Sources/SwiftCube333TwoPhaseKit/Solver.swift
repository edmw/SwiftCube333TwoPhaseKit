// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

final public class Solver: Sendable {
    public init() {}

    /// Pre-generates the coordinate and pruning tables used by the search.
    ///
    /// By default the tables are generated lazily on the first `search`
    /// call, which makes that first call noticeably slower than subsequent
    /// ones. Calling `installTables()` generates them up front, for example
    /// on a background thread at app start, so that the first `search` runs
    /// at steady-state speed. The tables occupy about 2.2 MB of memory.
    ///
    /// Calling this method is optional: if you never call it, the tables are
    /// still generated on the first `search`. It is safe to call it any
    /// number of times and concurrently with `search`; the Swift runtime
    /// guarantees that the tables are generated exactly once, and later
    /// calls are no-ops.
    public static func installTables() {
        _ = CubieCubeData.shared
        _ = RawIndexMappings.shared
        _ = SymmetryTransformationTables.shared
        _ = CoordCubeData.shared
    }

    /// Searches for a solution for the given cube position.
    ///
    /// - Parameters:
    ///   - faceletString: The cube state encoded as a facelet string
    ///         (one character per sticker).
    ///   - maxDepth: The maximum allowed solution length in face turns.
    ///     Default: 21.
    ///   - probeMax: Upper bound on the number of search probes before
    ///     aborting. Default: 1 000 000.
    ///   - probeMin: Minimum number of probes to perform before
    ///     accepting an early solution. Default: 500.
    ///   - options: Solver configuration flags that influence search
    ///     strategy and output. Default: `[]`.
    /// - Returns: A `SolverSearchResult` describing either a found
    ///     solution or why none was found.
    /// - Throws: `SolverError` if the given facelet string is invalid or
    ///     represents an unsolvable cube.
    public func search(
        faceletString: String,
        maxDepth: Int = 21,
        probeMax: Int64 = 1_000_000,
        probeMin: Int64 = 500,
        options: SolverOptions = []
    ) throws -> SolverSearchResult {
        let cubieCube: CubieCube

        do {
            cubieCube = try CubieCube.from(faceletString)
        } catch let error as CubeCubieError {
            throw SolverError(from: error)
        }

        let state = SolverState(maxDepth: maxDepth, probeMax: probeMax, probeMin: probeMin)
        state.prepare(for: cubieCube)

        var searchResult: SolverSearchResult!

        let clock = ContinuousClock()
        let duration = clock.measure {
            if options.contains(.guaranteeOptimalSolution) {
                searchResult = searchOptimal(state, options)
            } else {
                searchResult = search(state, options)
            }
        }

        if options.contains(.measureSearchDuration) {
            switch searchResult! {
            case let .success(solution, _):
                searchResult = .success(solution: solution, duration: duration)
            case let .noSolution(reason):
                searchResult = .noSolution(reason: reason)
            }
        }
        return searchResult
    }

    internal func search(_ state: SolverState, _ options: SolverOptions) -> SolverSearchResult {
        state.length1 = state.isRec ? state.length1 : 0
        while state.length1 < state.solLen {
            defer {
                state.length1 += 1
            }

            state.maxDep2 = min(Constants.maxPhase2Depth, state.solLen - state.length1 - 1)

            state.urfIdx = state.isRec ? state.urfIdx : 0
            while state.urfIdx < 6 {
                defer {
                    state.urfIdx += 1
                }

                guard (state.conjMask & (1 << state.urfIdx)) == 0 else { continue }

                let ret = phase1PreMoves(
                    maxl: state.maxPreMoves,
                    lm: -30,
                    cubieCube: state.urfCubieCube[state.urfIdx],
                    ssym: UInt64(state.selfSym & 0xffff),
                    state,
                    options
                )
                if ret == .foundOrLimitReached {
                    return buildResult(solution: state.solution, or: .maxProbeLimitExceeded, options)
                }
            }
        }
        return buildResult(solution: state.solution, or: .maxDepthLimitReached, options)
    }

    internal func searchOptimal(_ state: SolverState, _ options: SolverOptions) -> SolverSearchResult {
        var maxprun1 = 0
        var maxprun2 = 0

        for i in 0..<6 {
            state.urfCoordCube[i].calcPruning(isPhase1: false)
            if i < 3 {
                maxprun1 = max(maxprun1, state.urfCoordCube[i].prun)
            } else {
                maxprun2 = max(maxprun2, state.urfCoordCube[i].prun)
            }
        }

        state.urfIdx = (maxprun2 > maxprun1) ? 3 : 0

        state.phase1Cubie[0] = state.urfCubieCube[state.urfIdx]

        let start = state.isRec ? state.length1 : 0

        for l1 in start..<state.solLen {
            state.length1 = l1

            let ud = state.urfCoordCube[0 + state.urfIdx]
            let rl = state.urfCoordCube[1 + state.urfIdx]
            let fb = state.urfCoordCube[2 + state.urfIdx]

            if ud.prun <= state.length1 && rl.prun <= state.length1 && fb.prun <= state.length1
                && phase1opt(state, options, ud, rl, fb, state.selfSym, state.length1, -1)
                    == .foundOrLimitReached
            {
                return buildResult(solution: state.solution, or: .maxProbeLimitExceeded, options)
            }
        }
        return buildResult(solution: state.solution, or: .maxDepthLimitReached, options)
    }

    private func buildResult(
        solution: Solution?,
        or noSolutionReason: SolverSearchResult.NoSolutionReason,
        _ options: SolverOptions
    ) -> SolverSearchResult {
        if let solutionString = solution?.toString(
            separatePhases: options.contains(.outputSeparatePhases),
            appendLength: options.contains(.outputAppendLength)
        ) {
            .success(solution: solutionString, duration: nil)
        } else {
            .noSolution(reason: noSolutionReason)
        }
    }
}
