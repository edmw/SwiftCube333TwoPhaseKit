// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

enum Coordinates: CaseIterable {
    case twist  // Corner orientations
    case flip  // Edge orientations
    case middleSlice  // Positions of UD slice edges
    case cornerPermutation  // Corner permutations
    case edgePermutation  // Edge permutations
    case middleSlicePermutation  // Permutations of UD slice edges
    case cornerCombination  // Corner combinations
}
