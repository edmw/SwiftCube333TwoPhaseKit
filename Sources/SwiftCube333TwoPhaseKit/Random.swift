// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

/// Generators for random cube states.
public enum Random {
    /// Returns a random, solvable cube state as a 54-character facelet string.
    ///
    /// Use it to create scrambles and test input for the solver.
    public static func faceletString() -> String {
        CubieCube.random().toFaceletString()
    }
}
