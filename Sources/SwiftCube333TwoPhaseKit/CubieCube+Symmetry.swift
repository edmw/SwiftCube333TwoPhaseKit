// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal extension CubieCube {
    func selfSymmetry() -> UInt64 {
        let data = CubieCubeData.shared

        let c = CubieCube(copy: self)
        let d = CubieCube()

        let cperm = c.getSymmetricCornerPermutationIndex() >> 4

        var sym: UInt64 = 0
        for urfInv in 0..<6 {
            let cpermx = c.getSymmetricCornerPermutationIndex() >> 4
            if cperm == cpermx {
                for i in 0..<16 {
                    Math.cornerConjugate(c, data.symmetryInverseComposition[0][i], into: d)
                    if d.ca == self.ca {
                        Math.edgeConjugate(c, data.symmetryInverseComposition[0][i], into: d)
                        if d.ea == self.ea {
                            let shift = min((urfInv << 4) | i, 48)
                            sym |= 1 << shift
                        }
                    }
                }
            }
            c.urfConjugate()
            if urfInv % 3 == 2 {
                c.invert()
            }
        }
        return sym
    }

    func urfConjugate() {
        let cubieCube = CubieCube()
        Math.cornerMultiplyFull(CubieCube.URF2, self, into: cubieCube)
        Math.cornerMultiplyFull(cubieCube, CubieCube.URF1, into: self)
        Math.edgeMultiply(CubieCube.URF2, self, into: cubieCube)
        Math.edgeMultiply(cubieCube, CubieCube.URF1, into: self)
    }

    static func getInversePermutationSymmetry(index: Int, symmetry: Int, isCorner: Bool) -> Int {
        let data = CubieCubeData.shared
        let rawIndexMappings = RawIndexMappings.shared

        var idxi = Int(rawIndexMappings.edgePermutationInverseUnderSymmetry[index])
        if isCorner {
            idxi = eSym2CSym(idxi)
        }
        return (idxi & 0xfff0) | data.symmetryComposition[idxi & 0xf][symmetry]
    }
}

private extension CubieCube {
    static var URF1: Self {
        Self(
            cornerPermutationIndex: 2531,
            cornerTwistIndex: 1373,
            edgePermutationIndex: 67026819,
            edgeFlipIndex: 1367
        )
    }
    static var URF2: Self {
        Self(
            cornerPermutationIndex: 2089,
            cornerTwistIndex: 1906,
            edgePermutationIndex: 322752913,
            edgeFlipIndex: 2040
        )
    }
}
