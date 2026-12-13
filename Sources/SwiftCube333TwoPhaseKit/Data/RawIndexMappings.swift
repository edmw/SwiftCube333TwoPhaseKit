// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

// swiftlint:disable file_length

// swiftlint:disable type_body_length
internal struct RawIndexMappings: @unchecked Sendable {
    // Thread safety: `static let` initialization is guaranteed by the Swift
    // runtime to happen exactly once, even under concurrent first access, and
    // all tables are immutable after generation, so concurrent reads are safe.
    // `@unchecked Sendable` is required because the table storage uses
    // reference types that are not `Sendable` themselves.
    static let shared: RawIndexMappings = {
        let cubieCubeData = CubieCubeData.shared
        return RawIndexMappings(
            tableOfCubeSymmetries: cubieCubeData.cubeSymmetry,
            mappingForSymmetryInverseComposition: cubieCubeData.symmetryInverseComposition
        )
    }()

    static let numberOfTwistRawIndexes: Int = 2187
    static let numberOfTwistSymmetryReducedIndexes: Int = 324

    static let numberOfFlipRawIndexes: Int = 2048
    static let numberOfFlipSymmetryReducedIndexes: Int = 336

    static let numberOfPermutationRawIndexes: Int = 40320
    static let numberOfPermSymmetryReducedIndexes: Int = 2768

    static let numberOfMiddleSlicePermutationIndexes: Int = 24

    // Edge orientation

    let flipSymmetryReducedToRaw: FlipSymmetryReducedToRawTable
    let flipRawToSymmetryReduced: FlipRawToSymmetryReducedTable
    let flipSymmetryReducedToRawFull: FlipSymmetryReducedToRawFullTable
    let flipSymmetryState: FlipSymmetryStateTable

    // Corner orientation

    let twistSymmetryReducedToRaw: TwistSymmetryReducedToRawTable
    let twistRawToSymmetryReduced: TwistRawToSymmetryReducedTable
    let twistSymmetryState: TwistSymmetryStateTable

    // Edge permutation

    let edgePermutationSymmetryReducedToRaw: EdgePermutationSymmetryReducedToRawTable
    let edgePermutationRawToSymmetryReduced: EdgePermutationRawToSymmetryReducedTable
    let permutationSymmetryState: PermutationSymmetryStateTable

    // Permutation -> Combination

    let permutationToCornerCombinationParity: PermutationToCornerCombinationParityTable

    // Permutation Inverses

    let edgePermutationInverseUnderSymmetry: EdgePermutationInverseUnderSymmetryTable
    let middleSlicePermutationInverse: MiddleSlicePermutationInverseTable

    init(
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) {
        var flipS2RF = ContiguousArray<UInt16>(repeating: 0, count: FlipS2RFTag.size)

        let flipraw = Self.buildFlipSym2Raw(
            flipS2RF: &flipS2RF,
            tableOfCubeSymmetries: tableOfCubeSymmetries,
            mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
        )
        self.flipSymmetryReducedToRaw = flipraw.flipS2R
        self.flipRawToSymmetryReduced = flipraw.flipR2S
        self.flipSymmetryState = flipraw.symStateFlip

        let twistraw = Self.buildTwistSym2Raw(
            flipS2RF: &flipS2RF,
            tableOfCubeSymmetries: tableOfCubeSymmetries,
            mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
        )
        self.twistSymmetryReducedToRaw = twistraw.twistS2R
        self.twistRawToSymmetryReduced = twistraw.twistR2S
        self.twistSymmetryState = twistraw.symStateTwist

        let permraw = Self.buildPermSym2Raw(
            flipS2RF: &flipS2RF,
            tableOfCubeSymmetries: tableOfCubeSymmetries,
            mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
        )
        self.edgePermutationSymmetryReducedToRaw = permraw.edgePermS2R
        self.edgePermutationRawToSymmetryReduced = permraw.edgePermR2S
        self.permutationSymmetryState = permraw.symStatePerm

        self.flipSymmetryReducedToRawFull = FlipSymmetryReducedToRawFullTable(buffer: flipS2RF)

        self.permutationToCornerCombinationParity = Self.buildPermToCornerCombParity(
            ePermS2R: edgePermutationSymmetryReducedToRaw,
            ePermR2S: edgePermutationRawToSymmetryReduced
        )

        self.edgePermutationInverseUnderSymmetry = Self.buildEdgePermInvSym(
            ePermS2R: edgePermutationSymmetryReducedToRaw,
            ePermR2S: edgePermutationRawToSymmetryReduced
        )

        self.middleSlicePermutationInverse = Self.buildMSlicePermInv()
    }

    // swiftlint: disable function_body_length function_parameter_count cyclomatic_complexity
    @discardableResult
    private static func makeS2R<A1D: UInt16Array1D & MutableCollection & RangeReplaceableCollection>(
        numberOfRawIndexes: Int,
        symmetryReducedToRawArray: inout A1D,
        rawToSymmetryReducedArray: inout A1D,
        symmetryStateArray: inout A1D,
        coord: Coordinates,
        flipS2RF: inout A1D,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) -> Int {
        let c = CubieCube()
        let d = CubieCube()

        var count = 0
        var index = 0

        for i in 0..<numberOfRawIndexes {
            guard rawToSymmetryReducedArray[i] == 0 else { continue }

            switch coord {
            case .twist: c.setCornerTwist(for: i)
            case .flip: c.setEdgeFlip(for: i)
            case .edgePermutation: c.setEdgePermutation8(for: i)
            default: break
            }

            let numberOfSymmetries = Constants.numberOfSymmetries
            let symmetryIndexIncrement: Int
            switch coord {
            case .twist:
                symmetryIndexIncrement = 2  // only even
            case .flip:
                symmetryIndexIncrement = 2  // only even
            default:
                symmetryIndexIncrement = 1  // all 16
            }
            for symmetry in stride(from: 0, to: numberOfSymmetries, by: symmetryIndexIncrement) {
                if coord == .twist {
                    // Corners
                    Math.cornerConjugate(
                        on: c,
                        symmetryIndex: symmetry,
                        into: d,
                        tableOfCubeSymmetries: tableOfCubeSymmetries,
                        mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
                    )
                } else {
                    // Edges
                    Math.edgeConjugate(
                        on: c,
                        symmetryIndex: symmetry,
                        into: d,
                        tableOfCubeSymmetries: tableOfCubeSymmetries,
                        mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
                    )
                }

                switch coord {
                case .twist: index = d.getCornerTwistIndex()
                case .flip: index = d.getEdgeFlipIndex()
                case .edgePermutation: index = d.getEdgePermutation8Index()
                default: break
                }

                // Raw to SymmetryReduced
                let symmetryIndex = (count << 4 | symmetry) / symmetryIndexIncrement
                rawToSymmetryReducedArray[index] = UInt16(symmetryIndex)

                // Symmetry State
                if index == i {
                    symmetryStateArray[count] |= 1 << (symmetry / symmetryIndexIncrement)
                }

                // flipSymmetryReducedToRawFull
                if coord == .flip && Constants.useTwistFlipPruning {
                    flipS2RF[(count << 3) | (symmetry >> 1)] = UInt16(index)
                }
            }

            // Symmetry Reduced to Raw
            symmetryReducedToRawArray[count] = UInt16(i)

            count += 1
        }
        return count
    }
    // swiftlint: enable function_body_length function_parameter_count cyclomatic_complexity

    private static func buildTwistSym2Raw(
        flipS2RF: inout ContiguousArray<UInt16>,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) -> TwistSym2RawTables {
        var twistS2R = ContiguousArray<UInt16>(repeating: 0, count: TwistS2RTag.size)
        var twistR2S = ContiguousArray<UInt16>(repeating: 0, count: TwistR2STag.size)
        var symStateTwist = ContiguousArray<UInt16>(repeating: 0, count: TwistSymStateTag.size)
        makeS2R(
            numberOfRawIndexes: Self.numberOfTwistRawIndexes,
            symmetryReducedToRawArray: &twistS2R,
            rawToSymmetryReducedArray: &twistR2S,
            symmetryStateArray: &symStateTwist,
            coord: .twist,
            flipS2RF: &flipS2RF,
            tableOfCubeSymmetries: tableOfCubeSymmetries,
            mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
        )
        return TwistSym2RawTables(
            twistS2R: TwistSymmetryReducedToRawTable(buffer: twistS2R),
            twistR2S: TwistRawToSymmetryReducedTable(buffer: twistR2S),
            symStateTwist: TwistSymmetryStateTable(buffer: symStateTwist)
        )
    }

    private static func buildFlipSym2Raw(
        flipS2RF: inout ContiguousArray<UInt16>,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) -> FlipSym2RawTables {
        var flipS2R = ContiguousArray<UInt16>(repeating: 0, count: FlipS2RTag.size)
        var flipR2S = ContiguousArray<UInt16>(repeating: 0, count: FlipR2STag.size)
        var symStateFlip = ContiguousArray<UInt16>(repeating: 0, count: FlipSymStateTag.size)
        makeS2R(
            numberOfRawIndexes: Self.numberOfFlipRawIndexes,
            symmetryReducedToRawArray: &flipS2R,
            rawToSymmetryReducedArray: &flipR2S,
            symmetryStateArray: &symStateFlip,
            coord: .flip,
            flipS2RF: &flipS2RF,
            tableOfCubeSymmetries: tableOfCubeSymmetries,
            mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
        )
        return FlipSym2RawTables(
            flipS2R: FlipSymmetryReducedToRawTable(buffer: flipS2R),
            flipR2S: FlipRawToSymmetryReducedTable(buffer: flipR2S),
            symStateFlip: FlipSymmetryStateTable(buffer: symStateFlip)
        )
    }

    private static func buildPermSym2Raw(
        flipS2RF: inout ContiguousArray<UInt16>,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) -> PermSym2RawTables {
        var edgePermS2R = ContiguousArray<UInt16>(repeating: 0, count: EdgePermS2RTag.size)
        var edgePermR2S = ContiguousArray<UInt16>(repeating: 0, count: EdgePermR2STag.size)
        var symStatePerm = ContiguousArray<UInt16>(repeating: 0, count: PermSymStateTag.size)
        makeS2R(
            numberOfRawIndexes: Self.numberOfPermutationRawIndexes,
            symmetryReducedToRawArray: &edgePermS2R,
            rawToSymmetryReducedArray: &edgePermR2S,
            symmetryStateArray: &symStatePerm,
            coord: .edgePermutation,
            flipS2RF: &flipS2RF,
            tableOfCubeSymmetries: tableOfCubeSymmetries,
            mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
        )
        return PermSym2RawTables(
            edgePermS2R: EdgePermutationSymmetryReducedToRawTable(buffer: edgePermS2R),
            edgePermR2S: EdgePermutationRawToSymmetryReducedTable(buffer: edgePermR2S),
            symStatePerm: PermutationSymmetryStateTable(buffer: symStatePerm)
        )
    }

    private static func buildPermToCornerCombParity(
        ePermS2R: EdgePermutationSymmetryReducedToRawTable,
        ePermR2S: EdgePermutationRawToSymmetryReducedTable,
    ) -> PermutationToCornerCombinationParityTable {
        var perm2CombP = ContiguousArray<UInt8>(repeating: 0, count: Perm2CCombPTag.size)

        let cubieCube = CubieCube()
        for i in 0..<Self.numberOfPermSymmetryReducedIndexes {
            cubieCube.setEdgePermutation8(for: Int(ePermS2R[i]))
            let parityOffset: Int
            if Constants.useCombinationPruning {
                parityOffset = Math.getNParity(Int(ePermS2R[i]), 8) * 70
            } else {
                parityOffset = 0
            }
            perm2CombP[i] = UInt8(Math.getCombination(cubieCube.ea, 0, true) + parityOffset)
            cubieCube.invert()
        }
        return PermutationToCornerCombinationParityTable(buffer: perm2CombP)
    }

    private static func buildEdgePermInvSym(
        ePermS2R: EdgePermutationSymmetryReducedToRawTable,
        ePermR2S: EdgePermutationRawToSymmetryReducedTable,
    ) -> EdgePermutationInverseUnderSymmetryTable {
        var permInvEdgeSym = ContiguousArray<UInt16>(repeating: 0, count: EdgePermInvSymTag.size)

        let cubieCube = CubieCube()
        for i in 0..<Self.numberOfPermSymmetryReducedIndexes {
            cubieCube.setEdgePermutation8(for: Int(ePermS2R[i]))
            cubieCube.invert()
            permInvEdgeSym[i] = UInt16(ePermR2S[cubieCube.getEdgePermutation8Index()])
        }
        return EdgePermutationInverseUnderSymmetryTable(buffer: permInvEdgeSym)
    }

    private static func buildMSlicePermInv() -> MiddleSlicePermutationInverseTable {
        var mPermInv = ContiguousArray<UInt8>(repeating: 0, count: MSlicePermInvTag.size)

        let cubieCube = CubieCube()
        for i in 0..<Self.numberOfMiddleSlicePermutationIndexes {
            cubieCube.setMiddleSlicePermutation(for: i)
            cubieCube.invert()
            mPermInv[i] = UInt8(cubieCube.getMiddleSlicePermutationIndex())
        }
        return MiddleSlicePermutationInverseTable(buffer: mPermInv)
    }

}

private struct TwistSym2RawTables {
    let twistS2R: TwistSymmetryReducedToRawTable
    let twistR2S: TwistRawToSymmetryReducedTable
    let symStateTwist: TwistSymmetryStateTable
}

private struct FlipSym2RawTables {
    let flipS2R: FlipSymmetryReducedToRawTable
    let flipR2S: FlipRawToSymmetryReducedTable
    let symStateFlip: FlipSymmetryStateTable
}

private struct PermSym2RawTables {
    let edgePermS2R: EdgePermutationSymmetryReducedToRawTable
    let edgePermR2S: EdgePermutationRawToSymmetryReducedTable
    let symStatePerm: PermutationSymmetryStateTable
}

// MARK: - Types

internal struct FlipS2RTag: DataTableTag {
    static let size = RawIndexMappings.numberOfFlipSymmetryReducedIndexes
}
internal typealias FlipSymmetryReducedToRawTable = DataTable<FlipS2RTag, UInt16>

internal struct FlipS2RFTag: DataTableTag {
    static let size = RawIndexMappings.numberOfFlipSymmetryReducedIndexes * 8
}
internal typealias FlipSymmetryReducedToRawFullTable = DataTable<FlipS2RFTag, UInt16>

internal struct FlipR2STag: DataTableTag {
    static let size = RawIndexMappings.numberOfFlipRawIndexes
}
internal typealias FlipRawToSymmetryReducedTable = DataTable<FlipR2STag, UInt16>

internal struct FlipSymStateTag: DataTableTag {
    static let size = RawIndexMappings.numberOfFlipSymmetryReducedIndexes
}
internal typealias FlipSymmetryStateTable = DataTable<FlipSymStateTag, UInt16>

internal struct TwistS2RTag: DataTableTag {
    static let size = RawIndexMappings.numberOfTwistSymmetryReducedIndexes
}
internal typealias TwistSymmetryReducedToRawTable = DataTable<TwistS2RTag, UInt16>

internal struct TwistR2STag: DataTableTag {
    static let size = RawIndexMappings.numberOfTwistRawIndexes
}
internal typealias TwistRawToSymmetryReducedTable = DataTable<TwistR2STag, UInt16>

internal struct TwistSymStateTag: DataTableTag {
    static let size = RawIndexMappings.numberOfTwistSymmetryReducedIndexes
}
internal typealias TwistSymmetryStateTable = DataTable<TwistSymStateTag, UInt16>

internal struct EdgePermS2RTag: DataTableTag {
    static let size = RawIndexMappings.numberOfPermSymmetryReducedIndexes
}
internal typealias EdgePermutationSymmetryReducedToRawTable = DataTable<EdgePermS2RTag, UInt16>

internal struct EdgePermR2STag: DataTableTag {
    static let size = RawIndexMappings.numberOfPermutationRawIndexes
}
internal typealias EdgePermutationRawToSymmetryReducedTable = DataTable<EdgePermR2STag, UInt16>

internal struct PermSymStateTag: DataTableTag {
    static let size = RawIndexMappings.numberOfPermSymmetryReducedIndexes
}
internal typealias PermutationSymmetryStateTable = DataTable<PermSymStateTag, UInt16>

internal struct Perm2CCombPTag: DataTableTag {
    static let size = RawIndexMappings.numberOfPermSymmetryReducedIndexes
}
internal typealias PermutationToCornerCombinationParityTable = DataTable<Perm2CCombPTag, UInt8>

internal struct EdgePermInvSymTag: DataTableTag {
    static let size = RawIndexMappings.numberOfPermSymmetryReducedIndexes
}
internal typealias EdgePermutationInverseUnderSymmetryTable = DataTable<EdgePermInvSymTag, UInt16>

internal struct MSlicePermInvTag: DataTableTag {
    static let size = RawIndexMappings.numberOfMiddleSlicePermutationIndexes
}
internal typealias MiddleSlicePermutationInverseTable = DataTable<MSlicePermInvTag, UInt8>

// swiftlint:enable type_body_length
