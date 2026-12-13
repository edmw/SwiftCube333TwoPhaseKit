// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation

/// Errors that the solver throws when the given facelet string does not
/// describe a valid, solvable cube state.
public enum SolverError: Error, Equatable, Sendable {
    /// The facelet string does not contain exactly eight distinct corners.
    case missingOrDuplicateCorners
    /// The facelet string does not contain exactly twelve distinct edges.
    case missingOrDuplicateEdges
    /// The corner orientations violate the twist parity invariant
    /// (the sum of all corner twists must be divisible by three).
    case invalidCornerOrientation
    /// The edge orientations violate the flip parity invariant
    /// (the sum of all edge flips must be even).
    case invalidEdgeOrientation
    /// The corner and edge permutations have incompatible parity,
    /// so the cube state cannot be solved.
    case incompatiblePermutationParity
    /// The facelet string contains an invalid character.
    /// The associated value is the invalid facelet string.
    case invalidFaceletString(String)
    /// The facelet string does not have the expected length.
    /// The associated values are the expected and the actual length.
    case invalidFaceletStringLength(expected: Int, actual: Int)
}

extension SolverError {
    internal init(from error: CubeCubieError) {
        switch error {
        case .missingOrDuplicateCorners:
            self = .missingOrDuplicateCorners
        case .missingOrDuplicateEdges:
            self = .missingOrDuplicateEdges
        case .invalidCornerOrientation:
            self = .invalidCornerOrientation
        case .invalidEdgeOrientation:
            self = .invalidEdgeOrientation
        case .incompatiblePermutationParity:
            self = .incompatiblePermutationParity
        case .invalidFaceletString(let string):
            self = .invalidFaceletString(string)
        case .invalidFaceletStringLength(let expected, let actual):
            self = .invalidFaceletStringLength(expected: expected, actual: actual)
        }
    }
}

extension SolverError: LocalizedError {
    /// A human-readable description of the error.
    public var errorDescription: String? {
        switch self {
        case .missingOrDuplicateCorners:
            return "Missing or duplicate corners in cube state"
        case .missingOrDuplicateEdges:
            return "Missing or duplicate edges in cube state"
        case .invalidCornerOrientation:
            return "Invalid corner orientation (twist parity) for cube state"
        case .invalidEdgeOrientation:
            return "Invalid edge orientation (flip parity) for cube state"
        case .incompatiblePermutationParity:
            return "Incompatible permutation parity for cube state"
        case .invalidFaceletString(let string):
            return "Invalid facelet string: \(string)"
        case .invalidFaceletStringLength(let expected, let actual):
            return "Invalid facelet string length: expected \(expected), got \(actual)"
        }
    }
}
