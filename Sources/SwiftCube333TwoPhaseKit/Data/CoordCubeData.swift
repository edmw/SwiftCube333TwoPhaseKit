// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

// swiftlint: disable file_length

import Foundation

// swiftlint:disable type_body_length
internal final class CoordCubeData: @unchecked Sendable {
    // Thread safety: `static let` initialization is guaranteed by the Swift
    // runtime to happen exactly once, even under concurrent first access, and
    // all tables are immutable after generation, so concurrent reads are safe.
    // `@unchecked Sendable` is required because the table storage uses
    // reference types that are not `Sendable` themselves.
    static let shared: CoordCubeData = {
        CoordCubeData()
    }()

    // Phase 1:

    internal let cornerOrientationAfterMove: TwistMoveMatrix
    internal let edgeOrientationAfterMove: FlipMoveMatrix

    internal let udSlicePositionAfterMove: UDSliceMoveMatrix
    internal let udSliceSymmetryConjugate: UDSliceConjugateMatrix

    internal let udSliceAndCornerOrientationPruning: UDSliceTwistPruningTable
    internal let udSliceAndEdgeOrientationPruning: UDSliceFlipPruningTable
    internal let cornerOrientationAndEdgeOrientationPruning: TwistFlipPruningTable?

    // Phase 2:

    internal let cornerPermutationAfterMove: CPermutationMoveMatrix
    internal let edgePermutationAfterMove: EPermutationMoveMatrix

    internal let middleSlicePermutationAfterMove: MSlicePermutationMoveMatrix
    internal let middleSlicePermutationSymmetryConjugate: MSlicePermutationConjugateMatrix

    internal let cornerCombinationWithParityAfterMove: CCombinationParityMoveMatrix
    internal let cornerCombinationWithParitySymmetryConjugate: CCombinationParityConjugateMatrix

    internal let middleSliceAndCornerPermutationPruning: MCPermutationPruningTable
    internal let edgePermutationAndCornerCombinationPruning: EPermutationCCombinationParityPruningTable

    // swiftlint: disable function_body_length
    init() {
        // Transformations
        let cornerPermutationAfterMove = Self.buildCornerPermutationMoveMatrix()
        let edgePermutationAfterMove = Self.buildEdgePermutationMoveMatrix()
        let (middleSlicePermutationAfterMove, middleSlicePermutationSymmetryConjugate) =
            Self.buildMSlicePermutationMoveAndConjugateMatrix()
        let (cornerCombinationWithParityAfterMove, cornerCombinationWithParitySymmetryConjugate) =
            Self.buildCornerCombinationParityMoveAndConjugateMatrix()
        let edgeOrientationAfterMove = Self.buildFlipMoveMatrix()
        let cornerOrientationAfterMove = Self.buildTwistMoveMatrix()
        let (udSlicePositionAfterMove, udSliceSymmetryConjugate) =
            Self.buildUDSliceMoveAndConjugateMatrix()

        // Prunings
        let rawIndexMappings = RawIndexMappings.shared

        let middleSliceAndCornerPermutationPruning: MCPermutationPruningTable =
            Self.buildSymmetricPruningTable(
                rawMoveData: AnyDataMatrixFlat(middleSlicePermutationAfterMove),
                rawConjugateData: AnyDataMatrixFlat(middleSlicePermutationSymmetryConjugate),
                symmetryMoveMatrix: AnyDataMatrixFlat(cornerPermutationAfterMove),
                symmetryState: rawIndexMappings.permutationSymmetryState.data,
                pruningFlag: 0x8ea34,
                flipMoveData: AnyDataMatrixFlat(edgeOrientationAfterMove)
            )
        let edgePermutationAndCornerCombinationPruning: EPermutationCCombinationParityPruningTable =
            Self.buildSymmetricPruningTable(
                rawMoveData: AnyDataMatrixFlat(cornerCombinationWithParityAfterMove),
                rawConjugateData: AnyDataMatrixFlat(cornerCombinationWithParitySymmetryConjugate),
                symmetryMoveMatrix: AnyDataMatrixFlat(edgePermutationAfterMove),
                symmetryState: rawIndexMappings.permutationSymmetryState.data,
                pruningFlag: 0x7d824,
                flipMoveData: AnyDataMatrixFlat(edgeOrientationAfterMove)
            )
        let udSliceAndCornerOrientationPruning: UDSliceTwistPruningTable =
            Self.buildSymmetricPruningTable(
                rawMoveData: AnyDataMatrixFlat(udSlicePositionAfterMove),
                rawConjugateData: AnyDataMatrixFlat(udSliceSymmetryConjugate),
                symmetryMoveMatrix: AnyDataMatrixFlat(cornerOrientationAfterMove),
                symmetryState: rawIndexMappings.twistSymmetryState.data,
                pruningFlag: 0x69603,
                flipMoveData: AnyDataMatrixFlat(edgeOrientationAfterMove)
            )
        let udSliceAndEdgeOrientationPruning: UDSliceFlipPruningTable =
            Self.buildSymmetricPruningTable(
                rawMoveData: AnyDataMatrixFlat(udSlicePositionAfterMove),
                rawConjugateData: AnyDataMatrixFlat(udSliceSymmetryConjugate),
                symmetryMoveMatrix: AnyDataMatrixFlat(edgeOrientationAfterMove),
                symmetryState: rawIndexMappings.flipSymmetryState.data,
                pruningFlag: 0x69603,
                flipMoveData: AnyDataMatrixFlat(edgeOrientationAfterMove)
            )
        let cornerOrientationAndEdgeOrientationPruning: TwistFlipPruningTable? =
            Constants.useTwistFlipPruning
                ? Self.buildSymmetricPruningTable(
                    rawMoveData: nil,
                    rawConjugateData: nil,
                    symmetryMoveMatrix: AnyDataMatrixFlat(cornerOrientationAfterMove),
                    symmetryState: rawIndexMappings.twistSymmetryState.data,
                    pruningFlag: 0x19603,
                    flipMoveData: AnyDataMatrixFlat(edgeOrientationAfterMove)
                )
                : nil

        // Assign
        self.cornerOrientationAfterMove = cornerOrientationAfterMove
        self.edgeOrientationAfterMove = edgeOrientationAfterMove
        self.udSlicePositionAfterMove = udSlicePositionAfterMove
        self.udSliceSymmetryConjugate = udSliceSymmetryConjugate
        self.udSliceAndCornerOrientationPruning = udSliceAndCornerOrientationPruning
        self.udSliceAndEdgeOrientationPruning = udSliceAndEdgeOrientationPruning
        self.cornerOrientationAndEdgeOrientationPruning = cornerOrientationAndEdgeOrientationPruning
        self.cornerPermutationAfterMove = cornerPermutationAfterMove
        self.edgePermutationAfterMove = edgePermutationAfterMove
        self.middleSlicePermutationAfterMove = middleSlicePermutationAfterMove
        self.middleSlicePermutationSymmetryConjugate = middleSlicePermutationSymmetryConjugate
        self.cornerCombinationWithParityAfterMove = cornerCombinationWithParityAfterMove
        self.cornerCombinationWithParitySymmetryConjugate = cornerCombinationWithParitySymmetryConjugate
        self.middleSliceAndCornerPermutationPruning = middleSliceAndCornerPermutationPruning
        self.edgePermutationAndCornerCombinationPruning = edgePermutationAndCornerCombinationPruning
    }
    // swiftlint: enable function_body_length

    private static func buildCornerPermutationMoveMatrix() -> CPermutationMoveMatrix {
        let matrix = CPermutationMoveMatrixBuilder(0)
        let c = CubieCube()
        let d = CubieCube()
        for i in 0..<RawIndexMappings.numberOfPermSymmetryReducedIndexes {
            c.setCornerPermutation(for: CubieCube[symmetricEdgePermutationToRaw: i])
            for j in 0..<Constants.numberOfMovesPhase2 {
                let m = CubieCube[cubeMovement: MovePruning[mapToStandardFromUDMoveIndex: j]]
                Math.cornerMultiply(c, m, into: d)
                matrix[i, j] = UInt16(d.getSymmetricCornerPermutationIndex())
            }
        }
        return CPermutationMoveMatrix(buffer: matrix.data)
    }

    private static func buildEdgePermutationMoveMatrix() -> EPermutationMoveMatrix {
        let matrix = EPermutationMoveMatrixBuilder(0)
        let c = CubieCube()
        let d = CubieCube()
        for i in 0..<RawIndexMappings.numberOfPermSymmetryReducedIndexes {
            c.setEdgePermutation8(for: CubieCube[symmetricEdgePermutationToRaw: i])
            for j in 0..<Constants.numberOfMovesPhase2 {
                let m = CubieCube[cubeMovement: MovePruning[mapToStandardFromUDMoveIndex: j]]
                Math.edgeMultiply(c, m, into: d)
                matrix[i, j] = UInt16(d.getSymmetricEdgePermutation8Index())
            }
        }
        return EPermutationMoveMatrix(buffer: matrix.data)
    }

    private static func buildMSlicePermutationMoveAndConjugateMatrix(
    ) -> (MSlicePermutationMoveMatrix, MSlicePermutationConjugateMatrix) {
        let moveMatrix = MSlicePermutationMoveMatrixBuilder(0)
        let conjugateMatrix = MSlicePermutationConjugateMatrixBuilder(0)
        let c = CubieCube()
        let d = CubieCube()
        for i in 0..<RawIndexMappings.numberOfMiddleSlicePermutationIndexes {
            c.setMiddleSlicePermutation(for: i)
            for j in 0..<Constants.numberOfMovesPhase2 {
                let m = CubieCube[cubeMovement: MovePruning[mapToStandardFromUDMoveIndex: j]]
                Math.edgeMultiply(c, m, into: d)
                moveMatrix[i, j] = UInt16(d.getMiddleSlicePermutationIndex())
            }
            for j in 0..<16 {
                let s = CubieCube[leftSymmetryForProductOf: 0, withRightSymmetry: j]
                Math.edgeConjugate(c, s, into: d)
                conjugateMatrix[i, j] = UInt16(d.getMiddleSlicePermutationIndex())
            }
        }
        return (
            MSlicePermutationMoveMatrix(buffer: moveMatrix.data),
            MSlicePermutationConjugateMatrix(buffer: conjugateMatrix.data)
        )
    }

    private static func buildCornerCombinationParityMoveAndConjugateMatrix(
    ) -> (CCombinationParityMoveMatrix, CCombinationParityConjugateMatrix) {
        let moveMatrix = CCombinationParityMoveMatrixBuilder(0)
        let conjugateMatrix = CCombinationParityConjugateMatrixBuilder(0)
        let c = CubieCube()
        let d = CubieCube()
        for i in 0..<Constants.numberOfCombinationIndexes {
            c.setCornerCombination(for: i % 70)
            for j in 0..<Constants.numberOfMovesPhase2 {
                let m = CubieCube[cubeMovement: MovePruning[mapToStandardFromUDMoveIndex: j]]
                Math.cornerMultiply(c, m, into: d)
                let parityBit = Constants.phase2ParityMove >> j & 1
                let value = d.getCornerCombinationIndex() + 70 * (parityBit ^ (i / 70))
                moveMatrix[i, j] = UInt16(value)
            }
            for j in 0..<16 {
                let s = CubieCube[leftSymmetryForProductOf: 0, withRightSymmetry: j]
                Math.cornerConjugate(c, s, into: d)
                let value = d.getCornerCombinationIndex() + 70 * (i / 70)
                conjugateMatrix[i, j] = UInt16(value)
            }
        }
        return (
            CCombinationParityMoveMatrix(buffer: moveMatrix.data),
            CCombinationParityConjugateMatrix(buffer: conjugateMatrix.data)
        )
    }

    private static func buildFlipMoveMatrix() -> FlipMoveMatrix {
        let matrix = FlipMoveMatrixBuilder(0)
        let c = CubieCube()
        let d = CubieCube()
        for i in 0..<RawIndexMappings.numberOfFlipSymmetryReducedIndexes {
            c.setEdgeFlip(for: CubieCube[symmetricFlipToRaw: i])
            for j in 0..<Constants.numberOfMoves {
                let m = CubieCube[cubeMovement: j]
                Math.edgeMultiply(c, m, into: d)
                matrix[i, j] = UInt16(d.getSymmetricEdgeFlipIndex())
            }
        }
        return FlipMoveMatrix(buffer: matrix.data)
    }

    private static func buildTwistMoveMatrix() -> TwistMoveMatrix {
        let matrix = TwistMoveMatrixBuilder(0)
        let c = CubieCube()
        let d = CubieCube()
        for i in 0..<RawIndexMappings.numberOfTwistSymmetryReducedIndexes {
            c.setCornerTwist(for: CubieCube[symmetricTwistToRaw: i])
            for j in 0..<Constants.numberOfMoves {
                let m = CubieCube[cubeMovement: j]
                Math.cornerMultiply(c, m, into: d)
                matrix[i, j] = UInt16(d.getSymmetricCornerTwistIndex())
            }
        }
        return TwistMoveMatrix(buffer: matrix.data)
    }

    private static func buildUDSliceMoveAndConjugateMatrix(
    ) -> (UDSliceMoveMatrix, UDSliceConjugateMatrix) {
        let moveMatrix = UDSliceMoveMatrixBuilder(0)
        let conjugateMatrix = UDSliceConjugateMatrixBuilder(0)
        let c = CubieCube()
        let d = CubieCube()
        for i in 0..<Constants.numberOfSliceIndexes {
            c.setUDSlice(for: i)
            for j in stride(from: 0, to: Constants.numberOfMoves, by: 3) {
                let m = CubieCube[cubeMovement: j]
                Math.edgeMultiply(c, m, into: d)
                moveMatrix[i, j] = UInt16(d.getUDSlice())
            }
            for j in stride(from: 0, to: 16, by: 2) {
                let s = CubieCube[leftSymmetryForProductOf: 0, withRightSymmetry: j]
                Math.edgeConjugate(c, s, into: d)
                conjugateMatrix[i, j >> 1] = UInt16(d.getUDSlice())
            }
        }
        for i in 0..<Constants.numberOfSliceIndexes {
            for j in stride(from: 0, to: Constants.numberOfMoves, by: 3) {
                var udslice = Int(moveMatrix[i, j])
                for k in 1..<3 {
                    udslice = Int(moveMatrix[udslice, j])
                    moveMatrix[i, j + k] = UInt16(udslice)
                }
            }
        }
        return (
            UDSliceMoveMatrix(buffer: moveMatrix.data),
            UDSliceConjugateMatrix(buffer: conjugateMatrix.data)
        )
    }

    // MARK: - Prunings

    // swiftlint: disable function_body_length function_parameter_count cyclomatic_complexity
    private static func buildSymmetricPruningTable<T: DataTableTag, A1D: UInt16Array1D>(
        rawMoveData: AnyDataMatrixFlat<UInt16>?,
        rawConjugateData: AnyDataMatrixFlat<UInt16>?,
        symmetryMoveMatrix: AnyDataMatrixFlat<UInt16>,
        symmetryState: A1D,
        pruningFlag: Int,
        flipMoveData: AnyDataMatrixFlat<UInt16>,
        debug: Bool = false
    ) -> PruningTable<T> {
        let pruningData = PruningTableBuilder<T>(0)
        let isTwistFlipPruning = rawMoveData == nil

        let symShift = pruningFlag & 0xF
        let symMask = (1 << symShift) - 1

        let useSymMagic = ((pruningFlag >> 4) & 1) == 1
        let symMagic = useSymMagic ? CubieCube.SymE2CMagic : 0

        let isPhase2 = ((pruningFlag >> 5) & 1) == 1

        let invDepth = (pruningFlag >> 8) & 0xF
        let maxDepth = (pruningFlag >> 12) & 0xF
        let searchDepth = maxDepth

        let numberOfRawIndexes: Int
        if isTwistFlipPruning {
            numberOfRawIndexes = RawIndexMappings.numberOfFlipRawIndexes
        } else {
            numberOfRawIndexes = rawMoveData!.rows
        }
        let sizeOfPruningTable = numberOfRawIndexes * symmetryMoveMatrix.rows

        let numberOfMoves: Int
        if isPhase2 {
            numberOfMoves = 10  // Only UD moves
        } else {
            numberOfMoves = 18  // All moves
        }

        let nextAxisMagic = numberOfMoves == 10 ? 0x42 : 0x92492

        var done = 0

        var depth = pruningData.get(sizeOfPruningTable) - 1
        if depth == -1 {
            pruningData.clear(for: sizeOfPruningTable / 8 + 1)
            pruningData.set(0, 0 ^ 1)
            depth = 0
            done = 1
        }

        while depth < searchDepth {
            pruningData.mask(with: (depth + 1) * 0x11111111 ^ 0xFFFFFFFF)

            let inv = depth > invDepth
            let select = inv ? (depth + 2) : depth
            let selArrMask = select * 0x11111111
            let check = inv ? depth : (depth + 2)
            depth += 1
            let xorVal = depth ^ (depth + 1)

            var i = 0
            var val = 0
            while i < sizeOfPruningTable {
                defer {
                    i += 1
                    val >>= 4
                }
                if i & 7 == 0 {
                    val = pruningData[i >> 3]
                    if !hasZero(val ^ selArrMask) {
                        i += 7
                        continue
                    }
                }
                if (val & 0xF) != select {
                    continue
                }

                let raw = i % numberOfRawIndexes
                let sym = i / numberOfRawIndexes

                var flip = 0
                var fsym = 0
                if isTwistFlipPruning {
                    flip = CubieCube[symmetricFlipFromRaw: raw]
                    fsym = flip & 7
                    flip >>= 3
                }

                var m = 0
                while m < numberOfMoves {
                    defer {
                        m += 1
                    }
                    var symx = Int(symmetryMoveMatrix[sym, m])
                    let rawx: Int

                    if isTwistFlipPruning {
                        let sym8Index = (m << 3) | fsym
                        let sym8Value = CubieCube[compactSymmetricMovementTransformation: sym8Index]
                        let flipMoveVal = Int(flipMoveData[flip, sym8Value])
                        let xorVal = flipMoveVal ^ fsym ^ (symx & symMask)
                        rawx = CubieCube[symmetricFlipToRawFull: xorVal]
                    } else {
                        rawx = Int(rawConjugateData![Int(rawMoveData![raw, m]), symx & symMask])
                    }

                    symx >>= symShift
                    let idx = symx * numberOfRawIndexes + rawx
                    let prun = pruningData.get(idx)
                    if prun != check {
                        if prun < depth - 1 {
                            let extra = nextAxisMagic >> m & 3
                            m += extra
                        }
                        continue
                    }

                    done += 1

                    if inv {
                        pruningData.set(i, xorVal)
                        break
                    }

                    pruningData.set(idx, xorVal)

                    var symState = Int(symmetryState[symx])
                    var j = 1
                    while true {
                        defer {
                            j += 1
                        }

                        symState >>= 1
                        guard symState != 0 else { break }
                        guard symState & 1 == 1 else { continue }

                        var idxx = symx * numberOfRawIndexes
                        if isTwistFlipPruning {
                            let flipidx = CubieCube[symmetricFlipFromRaw: rawx] ^ j
                            idxx += CubieCube[symmetricFlipToRawFull: flipidx]
                        } else {
                            idxx += Int(rawConjugateData![rawx, j ^ (symMagic >> (j << 1) & 3)])
                        }

                        if pruningData.get(idxx) == check {
                            pruningData.set(idxx, xorVal)
                            done += 1
                        }
                    }
                }
            }
        }
        return PruningTable<T>(buffer: pruningData.data)
    }
    // swiftlint: enable function_body_length function_parameter_count cyclomatic_complexity

    private static func hasZero(_ val: Int) -> Bool {
        return ((val - 0x11111111) & ~val & 0x88888888) != 0
    }

}
// swiftlint:enable type_body_length

// MARK: - Types

internal struct CPermMoveTag: DataMatrixTag {
    static let rows = RawIndexMappings.numberOfPermSymmetryReducedIndexes
    static let cols = Constants.numberOfMovesPhase2
}
internal typealias CPermutationMoveMatrix = DataMatrixFlat<CPermMoveTag, UInt16>

internal struct EPermMoveTag: DataMatrixTag {
    static let rows = RawIndexMappings.numberOfPermSymmetryReducedIndexes
    static let cols = Constants.numberOfMovesPhase2
}
internal typealias EPermutationMoveMatrix = DataMatrixFlat<EPermMoveTag, UInt16>

internal struct MPermMoveTag: DataMatrixTag {
    static let rows = RawIndexMappings.numberOfMiddleSlicePermutationIndexes
    static let cols = Constants.numberOfMovesPhase2
}
internal typealias MSlicePermutationMoveMatrix = DataMatrixFlat<MPermMoveTag, UInt16>

internal struct MPermConjTag: DataMatrixTag {
    static let rows = RawIndexMappings.numberOfMiddleSlicePermutationIndexes
    static let cols = 16
}
internal typealias MSlicePermutationConjugateMatrix = DataMatrixFlat<MPermConjTag, UInt16>

internal struct CCombPMoveTag: DataMatrixTag {
    static let rows = Constants.numberOfCombinationIndexes
    static let cols = Constants.numberOfMovesPhase2
}
internal typealias CCombinationParityMoveMatrix = DataMatrixFlat<CCombPMoveTag, UInt16>

internal struct CCombPConjTag: DataMatrixTag {
    static let rows = Constants.numberOfCombinationIndexes
    static let cols = 16
}
internal typealias CCombinationParityConjugateMatrix = DataMatrixFlat<CCombPConjTag, UInt16>

internal struct FlipMoveTag: DataMatrixTag {
    static let rows = RawIndexMappings.numberOfFlipSymmetryReducedIndexes
    static let cols = Constants.numberOfMoves
}
internal typealias FlipMoveMatrix = DataMatrixFlat<FlipMoveTag, UInt16>

internal struct TwistMoveTag: DataMatrixTag {
    static let rows = RawIndexMappings.numberOfTwistSymmetryReducedIndexes
    static let cols = Constants.numberOfMoves
}
internal typealias TwistMoveMatrix = DataMatrixFlat<TwistMoveTag, UInt16>

internal struct UDSliceMoveTag: DataMatrixTag {
    static let rows = Constants.numberOfSliceIndexes
    static let cols = Constants.numberOfMoves
}
internal typealias UDSliceMoveMatrix = DataMatrixFlat<UDSliceMoveTag, UInt16>

internal struct UDSliceConjTag: DataMatrixTag {
    static let rows = Constants.numberOfSliceIndexes
    static let cols = 8
}
internal typealias UDSliceConjugateMatrix = DataMatrixFlat<UDSliceConjTag, UInt16>

internal struct EPermCCombPPrunTag: DataTableTag {
    static let size =
        Constants.numberOfCombinationIndexes
        * RawIndexMappings.numberOfPermSymmetryReducedIndexes / 8 + 1
}
internal typealias EPermutationCCombinationParityPruningTable = PruningTable<EPermCCombPPrunTag>

internal struct UDSliceTwistPrunTag: DataTableTag {
    static let size =
        Constants.numberOfSliceIndexes
        * RawIndexMappings.numberOfTwistSymmetryReducedIndexes / 8 + 1
}
internal typealias UDSliceTwistPruningTable = PruningTable<UDSliceTwistPrunTag>

internal struct UDSliceFlipPrunTag: DataTableTag {
    static let size =
        Constants.numberOfSliceIndexes
        * RawIndexMappings.numberOfFlipSymmetryReducedIndexes / 8 + 1
}
internal typealias UDSliceFlipPruningTable = PruningTable<UDSliceFlipPrunTag>

internal struct TwistFlipPrunTag: DataTableTag {
    static let size =
        RawIndexMappings.numberOfFlipRawIndexes
        * RawIndexMappings.numberOfTwistSymmetryReducedIndexes / 8 + 1
}
internal typealias TwistFlipPruningTable = PruningTable<TwistFlipPrunTag>

internal struct MCPermPrunTag: DataTableTag {
    static let size =
        RawIndexMappings.numberOfMiddleSlicePermutationIndexes
        * RawIndexMappings.numberOfPermSymmetryReducedIndexes / 8 + 1
}
internal typealias MCPermutationPruningTable = PruningTable<MCPermPrunTag>

// MARK: - Builders (generation-only)

internal typealias TwistMoveMatrixBuilder = DataMatrixFlatBuilder<TwistMoveTag, UInt16>
internal typealias FlipMoveMatrixBuilder = DataMatrixFlatBuilder<FlipMoveTag, UInt16>
internal typealias UDSliceMoveMatrixBuilder = DataMatrixFlatBuilder<UDSliceMoveTag, UInt16>
internal typealias UDSliceConjugateMatrixBuilder = DataMatrixFlatBuilder<UDSliceConjTag, UInt16>
internal typealias CPermutationMoveMatrixBuilder = DataMatrixFlatBuilder<CPermMoveTag, UInt16>
internal typealias EPermutationMoveMatrixBuilder = DataMatrixFlatBuilder<EPermMoveTag, UInt16>
internal typealias MSlicePermutationMoveMatrixBuilder = DataMatrixFlatBuilder<MPermMoveTag, UInt16>
internal typealias MSlicePermutationConjugateMatrixBuilder = DataMatrixFlatBuilder<MPermConjTag, UInt16>
internal typealias CCombinationParityMoveMatrixBuilder = DataMatrixFlatBuilder<CCombPMoveTag, UInt16>
internal typealias CCombinationParityConjugateMatrixBuilder = DataMatrixFlatBuilder<CCombPConjTag, UInt16>
