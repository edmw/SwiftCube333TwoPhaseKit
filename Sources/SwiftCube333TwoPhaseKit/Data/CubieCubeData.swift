// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal struct CubieCubeData: @unchecked Sendable {
    // Thread safety: `static let` initialization is guaranteed by the Swift
    // runtime to happen exactly once, even under concurrent first access, and
    // all tables are immutable after generation, so concurrent reads are safe.
    // `@unchecked Sendable` is required because the table storage uses
    // reference types that are not `Sendable` themselves.
    static let shared: CubieCubeData = {
        CubieCubeData()
    }()

    let cubeMovement: CubeMovements
    let cubeSymmetry: CubeSymmetries
    let symmetryComposition: SymmetryCompositions
    let symmetryInverseComposition: SymmetryInverseCompositions

    init() {
        let prepared = CubieCubeData.prepare()
        self.cubeMovement = prepared.movement
        self.cubeSymmetry = prepared.symmetry
        self.symmetryComposition = prepared.symmetryComposition
        self.symmetryInverseComposition = prepared.symmetryInverseComposition
    }

    private static func prepare() -> PreparedCubieData {
        var cubeMovement = CubeMovementsBuilder(CubieCube.init)
        var cubeSymmetry = CubeSymmetriesBuilder(CubieCube.init)
        var symmetryComposition = SymmetryCompositionsBuilder(0)
        var symmetryInverseComposition = SymmetryInverseCompositionsBuilder(0)
        buildMovements(into: &cubeMovement)
        buildSymmetries(into: &cubeSymmetry)
        buildSymmetryCompositions(
            into: &symmetryComposition,
            and: &symmetryInverseComposition,
            using: cubeSymmetry,
        )
        return PreparedCubieData(
            movement: CubeMovements(buffer: cubeMovement.data),
            symmetry: CubeSymmetries(buffer: cubeSymmetry.data),
            symmetryComposition: SymmetryCompositions(buffer: symmetryComposition.data),
            symmetryInverseComposition: SymmetryInverseCompositions(buffer: symmetryInverseComposition.data),
        )
    }

    private static func buildMovements(into cubeMovement: inout CubeMovementsBuilder) {
        cubeMovement[0] = CubieCube.U
        cubeMovement[3] = CubieCube.R
        cubeMovement[6] = CubieCube.F
        cubeMovement[9] = CubieCube.D
        cubeMovement[12] = CubieCube.L
        cubeMovement[15] = CubieCube.B
        for moveBaseIndex in stride(from: 0, to: Constants.numberOfMoves, by: 3) {
            for moveSubIndex in 0..<2 {
                let cubieCube = CubieCube()
                Math.edgeMultiply(
                    cubeMovement[moveBaseIndex + moveSubIndex],
                    cubeMovement[moveBaseIndex],
                    into: cubieCube
                )
                Math.cornerMultiply(
                    cubeMovement[moveBaseIndex + moveSubIndex],
                    cubeMovement[moveBaseIndex],
                    into: cubieCube
                )
                cubeMovement[moveBaseIndex + moveSubIndex + 1] = cubieCube
            }
        }
    }

    private static func buildSymmetries(
        into cubeSymmetry: inout CubeSymmetriesBuilder,
    ) {
        var cc1 = CubieCube()
        var cc2 = CubieCube()

        let symmetryNumbers = 0..<Constants.numberOfSymmetries

        let ccF2 = CubieCube(
            cornerPermutationIndex: 28783,
            cornerTwistIndex: 0,
            edgePermutationIndex: 259_268_407,
            edgeFlipIndex: 0
        )

        let ccU4 = CubieCube(
            cornerPermutationIndex: 15138,
            cornerTwistIndex: 0,
            edgePermutationIndex: 119_765_538,
            edgeFlipIndex: 7
        )

        let ccLR2 = CubieCube(
            cornerPermutationIndex: 5167,
            cornerTwistIndex: 0,
            edgePermutationIndex: 83_473_207,
            edgeFlipIndex: 0
        )
        for i in 0..<8 { ccLR2.ca[i] |= 3 << 3 }

        for symmetryIndex in symmetryNumbers {
            cubeSymmetry[symmetryIndex] = CubieCube(copy: cc1)
            Math.cornerMultiplyFull(cc1, ccU4, into: cc2)
            Math.edgeMultiply(cc1, ccU4, into: cc2)
            (cc2, cc1) = (cc1, cc2)
            if symmetryIndex % 4 == 3 {
                Math.cornerMultiplyFull(cc1, ccLR2, into: cc2)
                Math.edgeMultiply(cc1, ccLR2, into: cc2)
                (cc2, cc1) = (cc1, cc2)
            }
            if symmetryIndex % 8 == 7 {
                Math.cornerMultiplyFull(cc1, ccF2, into: cc2)
                Math.edgeMultiply(cc1, ccF2, into: cc2)
                (cc2, cc1) = (cc1, cc2)
            }
        }
    }

    private static func buildSymmetryCompositions(
        into symmetryComposition: inout SymmetryCompositionsBuilder,
        and symmetryInverseComposition: inout SymmetryInverseCompositionsBuilder,
        using cubeSymmetry: CubeSymmetriesBuilder,
    ) {
        let cubieCube = CubieCube()

        let symmetryNumbers = 0..<Constants.numberOfSymmetries

        for symmetryIndex in symmetryNumbers {
            for j in symmetryNumbers {
                Math.cornerMultiplyFull(
                    cubeSymmetry[symmetryIndex],
                    cubeSymmetry[j],
                    into: cubieCube
                )
                if let k = symmetryNumbers.first(where: { cubeSymmetry[$0].ca == cubieCube.ca }) {
                    symmetryComposition[symmetryIndex][j] = k
                    symmetryInverseComposition[k][j] = symmetryIndex
                }
            }
        }
    }
}

private struct PreparedCubieData {
    let movement: CubeMovements
    let symmetry: CubeSymmetries
    let symmetryComposition: SymmetryCompositions
    let symmetryInverseComposition: SymmetryInverseCompositions
}

private extension CubieCube {
    static var U: Self {
        Self(
            cornerPermutationIndex: 15120,
            cornerTwistIndex: 0,
            edgePermutationIndex: 119_750_400,
            edgeFlipIndex: 0
        )
    }
    static var R: Self {
        Self(
            cornerPermutationIndex: 21_021,
            cornerTwistIndex: 1494,
            edgePermutationIndex: 323_403_417,
            edgeFlipIndex: 0
        )
    }
    static var F: Self {
        Self(
            cornerPermutationIndex: 8064,
            cornerTwistIndex: 1236,
            edgePermutationIndex: 29_441_808,
            edgeFlipIndex: 550
        )
    }
    static var D: Self {
        Self(
            cornerPermutationIndex: 9,
            cornerTwistIndex: 0,
            edgePermutationIndex: 5880,
            edgeFlipIndex: 0
        )
    }
    static var L: Self {
        Self(
            cornerPermutationIndex: 1230,
            cornerTwistIndex: 412,
            edgePermutationIndex: 2_949_660,
            edgeFlipIndex: 0
        )
    }
    static var B: Self {
        Self(
            cornerPermutationIndex: 224,
            cornerTwistIndex: 137,
            edgePermutationIndex: 328_552,
            edgeFlipIndex: 137
        )
    }
}

// MARK: - Types

internal struct CubeMovementsTag: DataTableTag {
    static let size = Constants.numberOfMoves
}
internal typealias CubeMovements = DataTable<CubeMovementsTag, CubieCube>
internal typealias CubeMovementsBuilder = DataTableBuilder<CubeMovementsTag, CubieCube>

internal struct CubeSymmetriesTag: DataTableTag {
    static let size = Constants.numberOfSymmetries
}
internal typealias CubeSymmetries = DataTable<CubeSymmetriesTag, CubieCube>
internal typealias CubeSymmetriesBuilder = DataTableBuilder<CubeSymmetriesTag, CubieCube>

internal struct SymmetryCompositionTag: DataMatrixTag {
    static let rows = Constants.numberOfSymmetries
    static let cols = Constants.numberOfSymmetries
}
internal typealias SymmetryCompositions = DataMatrix<SymmetryCompositionTag, Int>
internal typealias SymmetryCompositionsBuilder = DataMatrixBuilder<SymmetryCompositionTag, Int>

internal struct SymmetryInverseCompositionTag: DataMatrixTag {
    static let rows = Constants.numberOfSymmetries
    static let cols = Constants.numberOfSymmetries
}
internal typealias SymmetryInverseCompositions = DataMatrix<SymmetryInverseCompositionTag, Int>
internal typealias SymmetryInverseCompositionsBuilder = DataMatrixBuilder<SymmetryInverseCompositionTag, Int>
