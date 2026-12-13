// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

/// The result of a solver search.
public enum SolverSearchResult: Equatable, Sendable {
    /// The reason why a search did not return a solution.
    public enum NoSolutionReason: Equatable, Sendable {
        /// The search explored solutions up to the maximum depth
        /// without finding a solution.
        case maxDepthLimitReached
        /// The search exceeded the maximum number of probes
        /// without finding a solution.
        case maxProbeLimitExceeded
    }

    /// A solution was found.
    ///
    /// - Parameters:
    ///   - solution: The solution as a string of Singmaster moves.
    ///   - duration: The time spent searching. Only set if the
    ///     `.measureSearchDuration` option was requested.
    case success(solution: String, duration: Duration?)

    /// No solution was found within the configured search bounds.
    ///
    /// - Parameter reason: The reason why the search stopped.
    case noSolution(reason: NoSolutionReason)
}
