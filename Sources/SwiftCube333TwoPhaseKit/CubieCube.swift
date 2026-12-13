// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

// MARK: - CubieCube

import Foundation

final internal class CubieCube {
    var ca: [Int8] = Array(0...7)
    var ea: [Int8] = stride(from: 0, to: 24, by: 2).map { Int8($0) }

    // MARK: Initialization

    init() {}

    init(
        cornerPermutationIndex: Int,
        cornerTwistIndex: Int,
        edgePermutationIndex: Int,
        edgeFlipIndex: Int
    ) {
        setCornerPermutation(for: cornerPermutationIndex)
        setCornerTwist(for: cornerTwistIndex)
        setEdgePermutation(for: edgePermutationIndex)
        setEdgeFlip(for: edgeFlipIndex)
    }

    init(copy c: CubieCube) {
        self.ca = c.ca
        self.ea = c.ea
    }

    // MARK: Creation

    static func random() -> CubieCube {
        // Any of 2048 possible valid edge orientations
        let eo = Int.random(in: 0..<2048)
        // Any of 2187 possible valid corner orientations
        let co = Int.random(in: 0..<2187)

        var ep: Int
        var cp: Int

        repeat {
            // Any of 12! possible edges positions
            ep = Int.random(in: 0..<479001600)
            // Any of 8! possible corner positions
            cp = Int.random(in: 0..<40320)
            // Cube is solvable if corners parity matches edges parity
        } while Math.getNParity(cp, 8) != Math.getNParity(ep, 12)

        return CubieCube(
            cornerPermutationIndex: cp,
            cornerTwistIndex: co,
            edgePermutationIndex: ep,
            edgeFlipIndex: eo
        )
    }

    // MARK: Copy

    @inline(__always)
    func copy(from c: CubieCube) {
        for i in 0..<8 { ca[i] = c.ca[i] }
        for i in 0..<12 { ea[i] = c.ea[i] }
    }

    // MARK: -

    static func getSkipMoves(_ ssym: UInt64) -> Int {
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        var ret = 0
        var sym = ssym
        var i = 1
        while (sym >> 1) != 0 {
            sym >>= 1
            if (sym & 1) == 1 {
                ret |= symmetryTransformationTables.symmetryMovementProhibitions[i]
            }
            i += 1
        }
        return ret
    }

    // MARK: - Phase 1 Coordinates
    // Twist: Orientation of 8 Corners
    // Flip: Orientation of 12 Edges
    // UDSlice: Positions of the 4 UDSlice edges (order ignored)

    func getCornerTwistIndex() -> Int {
        var index = 0
        for i in 0..<7 {
            index += (index << 1) + Int(ca[i] >> 3)
        }
        return index
    }

    func setCornerTwist(for index: Int) {
        var idx = index
        var twst = 15
        for i in (0...6).reversed() {
            let val = idx % 3
            twst -= val
            ca[i] = (ca[i] & 0x7) | Int8(val << 3)
            idx /= 3
        }
        ca[7] = (ca[7] & 0x7) | Int8((twst % 3) << 3)
    }

    func getSymmetricCornerTwistIndex() -> Int {
        return CubieCube[symmetricTwistFromRaw: self.getCornerTwistIndex()]
    }

    func getEdgeFlipIndex() -> Int {
        var index = 0
        for i in 0..<11 {
            index = (index << 1) | Int(ea[i] & 1)
        }
        return index
    }

    func setEdgeFlip(for index: Int) {
        var idx = index
        var parity = 0
        for i in stride(from: 10, through: 0, by: -1) {
            let val = idx & 1
            parity ^= val
            ea[i] = Int8((Int(ea[i]) & ~1) | val)
            idx >>= 1
        }
        ea[11] = Int8((Int(ea[11]) & ~1) | parity)
    }

    func getSymmetricEdgeFlipIndex() -> Int {
        return CubieCube[symmetricFlipFromRaw: self.getEdgeFlipIndex()]
    }

    func getUDSlice() -> Int {
        return 494 - Math.getCombination(ea, 8, true)
    }

    func setUDSlice(for index: Int) {
        Math.setCombination(&ea, 494 - index, 8, true)
    }

    // MARK: - Phase 2 Coordinates
    // Corner Permutation: Permutations of 8 corners
    // Edge Permutation: Permutations of edges (reduced to 8 UD edges)
    // Middle Slice Permutation : Permutations of 4 middle slice edges

    func getCornerPermutationIndex() -> Int {
        return Math.getNPerm(arr: ca, n: 8, isEdge: false)
    }

    func setCornerPermutation(for index: Int) {
        Math.setNPerm(arr: &ca, idx: index, n: 8, isEdge: false)
    }

    func getSymmetricCornerPermutationIndex() -> Int {
        return CubieCube.eSym2CSym(
            CubieCube[symmetricEdgePermutationFromRaw: self.getCornerPermutationIndex()]
        )
    }

    func setEdgePermutation(for index: Int) {
        Math.setNPerm(arr: &ea, idx: index, n: 12, isEdge: true)
    }

    func getEdgePermutation8Index() -> Int {
        Math.getNPerm(arr: ea, n: 8, isEdge: true)
    }

    func setEdgePermutation8(for index: Int) {
        Math.setNPerm(arr: &ea, idx: index, n: 8, isEdge: true)
    }

    func getSymmetricEdgePermutation8Index() -> Int {
        CubieCube[symmetricEdgePermutationFromRaw: getEdgePermutation8Index()]
    }

    func getMiddleSlicePermutationIndex() -> Int {
        Math.getNPerm(arr: ea, n: 12, isEdge: true) % 24
    }

    func setMiddleSlicePermutation(for index: Int) {
        Math.setNPerm(arr: &ea, idx: index, n: 12, isEdge: true)
    }

    // MARK: - Other Coordinates

    func getCornerCombinationIndex() -> Int {
        Math.getCombination(ca, 0, false)
    }

    func setCornerCombination(for index: Int) {
        Math.setCombination(&ca, index, 0, false)
    }

    static func eSym2CSym(_ idx: Int) -> Int {
        idx ^ ((SymE2CMagic >> ((idx & 0xf) << 1)) & 3)
    }

    static let SymE2CMagic = 0x00DDDD00
}
