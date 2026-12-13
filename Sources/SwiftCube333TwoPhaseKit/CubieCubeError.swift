// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum CubeCubieError: Error, Equatable {
    case missingOrDuplicateCorners
    case missingOrDuplicateEdges
    case invalidCornerOrientation
    case invalidEdgeOrientation
    case incompatiblePermutationParity
    case invalidFaceletString(String)
    case invalidFaceletStringLength(expected: Int, actual: Int)
}
