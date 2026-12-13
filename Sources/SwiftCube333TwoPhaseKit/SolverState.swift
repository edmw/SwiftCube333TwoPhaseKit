// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

final internal class SolverState {
    var move: [Int] = Array(repeating: 0, count: 31)

    var nodeUD = (0..<21).map { _ in CoordCube() }
    var nodeRL = (0..<21).map { _ in CoordCube() }
    var nodeFB = (0..<21).map { _ in CoordCube() }

    var selfSym: UInt64 = 0
    var conjMask: Int = 0
    var urfIdx: Int = 0

    var length1: Int = 0
    var depth1: Int = 0
    var maxDep2: Int = 0
    var solLen: Int = 0

    var solution: Solution?

    var probe: Int64 = 0
    var probeMax: Int64 = 0
    var probeMin: Int64 = 0
    var valid1: Int = 0
    var allowShorter: Bool = false

    var urfCubieCube = (0..<6).map { _ in CubieCube() }
    var urfCoordCube = (0..<6).map { _ in CoordCube() }
    var phase1Cubie = (0..<21).map { _ in CubieCube() }

    var preMoveCubes = (0..<Constants.maxPreMoves + 1).map { _ in CubieCube() }
    var preMoves = Array(repeating: 0, count: Constants.maxPreMoves)
    var preMoveLen: Int = 0
    var maxPreMoves: Int = 0

    // Recursion flag
    var isRec: Bool = false

    init(maxDepth: Int, probeMax: Int64, probeMin: Int64) {
        solLen = maxDepth + 1
        probe = 0
        self.probeMax = probeMax
        self.probeMin = min(probeMin, probeMax)
        solution = nil
        isRec = false
    }

    func prepare(for cubieCube: CubieCube) {
        conjMask = (Constants.shouldTryInverse ? 0 : 0x38) | (Constants.shouldTryThreeAxes ? 0 : 0x36)
        selfSym = cubieCube.selfSymmetry()

        if (selfSym >> 16 & 0xffff) != 0 { conjMask |= 0x12 }
        if (selfSym >> 32 & 0xffff) != 0 { conjMask |= 0x24 }
        if (selfSym >> 48 & 0xffff) != 0 { conjMask |= 0x38 }

        selfSym &= 0xffffffffffff  // only the lower 48 bits

        maxPreMoves = conjMask > 7 ? 0 : Constants.maxPreMoves

        for i in 0..<6 {
            urfCubieCube[i].copy(from: cubieCube)
            urfCoordCube[i].setWithPrun(with: urfCubieCube[i], depth: 20)
            cubieCube.urfConjugate()
            if i % 3 == 2 {
                cubieCube.invert()
            }
        }
    }
}
