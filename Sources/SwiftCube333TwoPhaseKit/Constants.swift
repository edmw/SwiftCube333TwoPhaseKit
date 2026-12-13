// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum Constants {

    // MARK: - Pruning Config

    static let useTwistFlipPruning = true
    static let useCombinationPruning = useTwistFlipPruning
    static let useConjugatePruning = useTwistFlipPruning

    // MARK: - Search Config

    static let maxPreMoves = 20
    static let shouldTryInverse = true
    static let shouldTryThreeAxes = true

    static let minPhase1PreLength = 7
    static let maxPhase2Depth = 12

    // MARK: - Move Counts

    static let numberOfMoves = 18
    static let numberOfMovesPhase2 = 10

    // MARK: - Symmetry Counts

    static let numberOfSymmetries = 16

    // MARK: -

    static let numberOfSliceIndexes = 495

    static let numberOfCombinationIndexes = useCombinationPruning ? 140 : 70

    static let phase2ParityMove = useCombinationPruning ? 0xA5 : 0
}
