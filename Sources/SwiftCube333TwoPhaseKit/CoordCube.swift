// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation

final internal class CoordCube {
    var twist = 0
    var tsym = 0
    var flip = 0
    var fsym = 0
    var slice = 0
    var prun = 0

    var twistc = 0
    var flipc = 0

    init() {}

    func set(from node: CoordCube) {
        self.twist = node.twist
        self.tsym = node.tsym
        self.flip = node.flip
        self.fsym = node.fsym
        self.slice = node.slice
        self.prun = node.prun

        if Constants.useConjugatePruning {
            self.twistc = node.twistc
            self.flipc = node.flipc
        }
    }

    @inline(__always)
    func calcPruning(isPhase1: Bool) {
        let data = CoordCubeData.shared

        let index1 =
            twist * Constants.numberOfSliceIndexes
            + Int(data.udSliceSymmetryConjugate[slice, tsym])
        let prun1 = Self.getPruning(data.udSliceAndCornerOrientationPruning, index1)
        let index2 =
            flip * Constants.numberOfSliceIndexes
            + Int(data.udSliceSymmetryConjugate[slice, fsym])
        let prun2 = Self.getPruning(data.udSliceAndEdgeOrientationPruning, index2)

        let prun3: Int
        if Constants.useConjugatePruning {
            let index3 = (twistc >> 3) << 11 | CubieCube[symmetricFlipToRawFull: flipc ^ (twistc & 7)]
            prun3 = Self.getPruning(data.cornerOrientationAndEdgeOrientationPruning!, index3)
        } else {
            prun3 = 0
        }

        let prun4: Int
        if Constants.useTwistFlipPruning {
            let index4 = twist << 11 | CubieCube[symmetricFlipToRawFull: (flip << 3) | (fsym ^ tsym)]
            prun4 = Self.getPruning(data.cornerOrientationAndEdgeOrientationPruning!, index4)
        } else {
            prun4 = 0
        }

        self.prun = max(max(prun1, prun2), max(prun3, prun4))
    }

    @inline(__always)
    @discardableResult
    func setWithPrun(with cubieCube: CubieCube, depth: Int) -> Bool {
        let data = CoordCubeData.shared

        self.twist = cubieCube.getSymmetricCornerTwistIndex()
        self.flip = cubieCube.getSymmetricEdgeFlipIndex()
        self.tsym = self.twist & 7
        self.twist >>= 3

        if Constants.useTwistFlipPruning {
            self.prun = Self.getPruning(
                data.cornerOrientationAndEdgeOrientationPruning!,
                (self.twist << 11) | CubieCube[symmetricFlipToRawFull: self.flip ^ self.tsym])
        } else {
            self.prun = 0
        }

        if self.prun > depth {
            return false
        }

        self.fsym = self.flip & 7
        self.flip >>= 3

        self.slice = cubieCube.getUDSlice()
        self.prun = max(
            self.prun,
            max(
                Self.getPruning(
                    data.udSliceAndCornerOrientationPruning,
                    self.twist * Constants.numberOfSliceIndexes
                        + Int(data.udSliceSymmetryConjugate[self.slice, self.tsym])),
                Self.getPruning(
                    data.udSliceAndEdgeOrientationPruning,
                    self.flip * Constants.numberOfSliceIndexes
                        + Int(data.udSliceSymmetryConjugate[self.slice, self.fsym]))
            )
        )

        if self.prun > depth {
            return false
        }

        if Constants.useConjugatePruning {
            let pruningCubieCube = CubieCube()
            Math.cornerConjugate(cubieCube, 1, into: pruningCubieCube)
            Math.edgeConjugate(cubieCube, 1, into: pruningCubieCube)
            self.twistc = pruningCubieCube.getSymmetricCornerTwistIndex()
            self.flipc = pruningCubieCube.getSymmetricEdgeFlipIndex()
            self.prun = max(
                self.prun,
                Self.getPruning(
                    data.cornerOrientationAndEdgeOrientationPruning!,
                    (self.twistc >> 3) << 11
                        | CubieCube[symmetricFlipToRawFull: self.flipc ^ (self.twistc & 7)]
                )
            )
        }

        return self.prun <= depth
    }

    // swiftlint: disable function_parameter_count
    @inline(__always)
    func doMovePrun(
        from coordCube: CoordCube,
        move m: Int,
        isPhase1: Bool,
        _ udSlicePositionAfterMove: UDSliceMoveMatrix,
        _ edgeOrientationAfterMove: FlipMoveMatrix,
        _ cornerOrientationAfterMove: TwistMoveMatrix,
        _ udSliceSymmetryConjugate: UDSliceConjugateMatrix,
        _ udSliceAndCornerOrientationPruning: UDSliceTwistPruningTable,
        _ udSliceAndEdgeOrientationPruning: UDSliceFlipPruningTable,
        _ cornerOrientationAndEdgeOrientationPruning: TwistFlipPruningTable?,
    ) -> Int {
        self.slice = Int(udSlicePositionAfterMove[coordCube.slice, m])

        self.flip = Int(
            edgeOrientationAfterMove[
                coordCube.flip, CubieCube[compactSymmetricMovementTransformation: (m << 3) | coordCube.fsym]
            ])
        self.fsym = (self.flip & 7) ^ coordCube.fsym
        self.flip >>= 3

        self.twist = Int(
            cornerOrientationAfterMove[
                coordCube.twist,
                CubieCube[compactSymmetricMovementTransformation: (m << 3) | coordCube.tsym]])
        self.tsym = (self.twist & 7) ^ coordCube.tsym
        self.twist >>= 3

        let index1 =
            self.twist * Constants.numberOfSliceIndexes
            + Int(udSliceSymmetryConjugate[self.slice, self.tsym])
        let prun1 = Self.getPruning(udSliceAndCornerOrientationPruning, index1)
        let index2 =
            self.flip * Constants.numberOfSliceIndexes
            + Int(udSliceSymmetryConjugate[self.slice, self.fsym])
        let prun2 = Self.getPruning(udSliceAndEdgeOrientationPruning, index2)
        let prun3: Int
        if Constants.useTwistFlipPruning {
            let index3 =
                self.twist << 11
                | CubieCube[symmetricFlipToRawFull: (self.flip << 3) | (self.fsym ^ self.tsym)]
            prun3 = Self.getPruning(cornerOrientationAndEdgeOrientationPruning!, index3)
        } else {
            prun3 = 0
        }

        self.prun = max(max(prun1, prun2), prun3)
        return self.prun
    }
    // swiftlint: enable function_parameter_count

    @inline(__always)
    func doMovePrunConj(
        from coordCube: CoordCube,
        move mInput: Int,
        _ edgeOrientationAfterMove: FlipMoveMatrix,
        _ cornerOrientationAfterMove: TwistMoveMatrix,
        _ cornerOrientationAndEdgeOrientationPruning: TwistFlipPruningTable?,
    ) -> Int {
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        let m = symmetryTransformationTables.symmetryMovementTransformation[3][mInput]

        let flipIndex = CubieCube[compactSymmetricMovementTransformation: (m << 3) | (coordCube.flipc & 7)]
        self.flipc = Int(edgeOrientationAfterMove[coordCube.flipc >> 3, flipIndex]) ^ (coordCube.flipc & 7)
        let twistIndex = symmetryTransformationTables.compactSymmetryMovementTransformation[
            (m << 3) | (coordCube.twistc & 7)]
        self.twistc =
            Int(cornerOrientationAfterMove[coordCube.twistc >> 3, twistIndex]) ^ (coordCube.twistc & 7)

        let index =
            (self.twistc >> 3) << 11
            | CubieCube[symmetricFlipToRawFull: self.flipc ^ (self.twistc & 7)]
        return Self.getPruning(cornerOrientationAndEdgeOrientationPruning!, index)
    }

    @inline(__always)
    internal static func getPruning<T: DataTableTag>(_ table: DataTable<T, Int>, _ index: Int) -> Int {
        let word = index >> 3  // index / 8
        let shift = (index & 7) << 2  // (index mod 8) * 4
        return (table[word] >> shift) & 0xF  // extract 4 bits
    }
}
