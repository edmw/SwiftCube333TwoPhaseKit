// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal extension CubieCube {
    func verify() throws {
        // Edges
        var edgeMask = 0
        var edgeSum = 0
        for edgeIndex in 0..<12 {
            edgeMask |= 1 << (ea[edgeIndex] >> 1)
            edgeSum ^= Int(ea[edgeIndex]) & 1
        }
        guard edgeMask == 0xfff else {
            throw CubeCubieError.missingOrDuplicateEdges
        }
        guard edgeSum == 0 else {
            throw CubeCubieError.invalidEdgeOrientation
        }
        // Corners
        var cornMask = 0
        var cornerSum = 0
        for cornerIndex in 0..<8 {
            cornMask |= 1 << (ca[cornerIndex] & 7)
            cornerSum += Int(ca[cornerIndex]) >> 3
        }
        guard cornMask == 0xff else {
            throw CubeCubieError.missingOrDuplicateCorners
        }
        guard cornerSum % 3 == 0 else {
            throw CubeCubieError.invalidCornerOrientation
        }
        // Parity
        // Parity of corners and edges must be the same
        let edgePermParity = Math.getNParity(Math.getNPerm(arr: ea, n: 12, isEdge: true), 12)
        let cornerPermParity = Math.getNParity(getCornerPermutationIndex(), 8)
        guard (edgePermParity ^ cornerPermParity) == 0 else {
            throw CubeCubieError.incompatiblePermutationParity
        }
    }
}
