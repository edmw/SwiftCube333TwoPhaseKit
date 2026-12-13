// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct SolverErrorTests {

    /// Every `SolverError` case must supply a human-readable message through
    /// `LocalizedError.errorDescription`, and that message must be what
    /// Foundation's `error.localizedDescription` reports for the error — the
    /// path that was broken before the type conformed to `LocalizedError`.
    @Test func testErrorDescriptionPerCase() {
        let cases: [(error: SolverError, expected: String)] = [
            (
                .missingOrDuplicateCorners,
                "Missing or duplicate corners in cube state"
            ),
            (
                .missingOrDuplicateEdges,
                "Missing or duplicate edges in cube state"
            ),
            (
                .invalidCornerOrientation,
                "Invalid corner orientation (twist parity) for cube state"
            ),
            (
                .invalidEdgeOrientation,
                "Invalid edge orientation (flip parity) for cube state"
            ),
            (
                .incompatiblePermutationParity,
                "Incompatible permutation parity for cube state"
            ),
            (
                .invalidFaceletString("XYZ"),
                "Invalid facelet string: XYZ"
            ),
            (
                .invalidFaceletStringLength(expected: 54, actual: 53),
                "Invalid facelet string length: expected 54, got 53"
            ),
        ]
        for (error, expected) in cases {
            #expect(error.errorDescription == expected)
            let asError: any Error = error
            #expect(asError.localizedDescription == expected)
        }
    }
}
