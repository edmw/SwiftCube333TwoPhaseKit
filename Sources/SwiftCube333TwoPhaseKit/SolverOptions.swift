// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

/// Options that control how the solver searches for a solution and formats its results.
public struct SolverOptions: OptionSet, Sendable {
    public let rawValue: Int

    public init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// Forces the solver to search for a provably optimal solution,
    /// which can increase search time.
    public static let guaranteeOptimalSolution = SolverOptions(rawValue: 1 << 0)

    /// Requests the inverse of the found solution instead of the forward sequence.
    public static let generateInverseSolution = SolverOptions(rawValue: 1 << 1)

    /// Measures and reports the time spent searching for a solution.
    public static let measureSearchDuration = SolverOptions(rawValue: 1 << 2)

    /// Outputs the total move count in the textual solution output.
    public static let outputAppendLength = SolverOptions(rawValue: 1 << 3)

    /// Outputs phase 1 and phase 2 moves as two separate sequences
    /// in the textual solution output.
    public static let outputSeparatePhases = SolverOptions(rawValue: 1 << 4)
}
