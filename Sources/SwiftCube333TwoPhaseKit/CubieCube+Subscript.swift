// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

extension CubieCube {
    @inline(__always)
    static subscript(cubeMovement index: Int) -> CubieCube {
        CubieCubeData.shared.cubeMovement[index]
    }

    @inline(__always)
    static subscript(cubeMovement move: Move) -> CubieCube {
        CubieCubeData.shared.cubeMovement[move.index]
    }

    @inline(__always)
    static subscript(cubeSymmetry index: Int) -> CubieCube {
        CubieCubeData.shared.cubeSymmetry[index]
    }

    @inline(__always)
    static subscript(multiplyLeftSymmetry lIndex: Int, withRightSymmetry rIndex: Int) -> Int {
        CubieCubeData.shared.symmetryComposition[lIndex][rIndex]
    }

    @inline(__always)
    static subscript(leftSymmetryForProductOf index: Int, withRightSymmetry rIndex: Int) -> Int {
        CubieCubeData.shared.symmetryInverseComposition[index][rIndex]
    }

    // Symmetric Transformations

    @inline(__always)
    static subscript(compactSymmetricMovementTransformation index: Int) -> Int {
        let symmetryTransformationTables = SymmetryTransformationTables.shared
        return symmetryTransformationTables.compactSymmetryMovementTransformation[index]
    }

    // Raw-Index Mappings

    @inline(__always)
    static subscript(symmetricEdgePermutationFromRaw index: Int) -> Int {
        Int(RawIndexMappings.shared.edgePermutationRawToSymmetryReduced[index])
    }

    @inline(__always)
    static subscript(symmetricEdgePermutationToRaw index: Int) -> Int {
        Int(RawIndexMappings.shared.edgePermutationSymmetryReducedToRaw[index])
    }

    @inline(__always)
    static subscript(symmetricFlipFromRaw index: Int) -> Int {
        Int(RawIndexMappings.shared.flipRawToSymmetryReduced[index])
    }

    @inline(__always)
    static subscript(symmetricFlipToRaw index: Int) -> Int {
        Int(RawIndexMappings.shared.flipSymmetryReducedToRaw[index])
    }

    @inline(__always)
    static subscript(symmetricFlipToRawFull index: Int) -> Int {
        Int(RawIndexMappings.shared.flipSymmetryReducedToRawFull[index])
    }

    @inline(__always)
    static subscript(symmetricTwistFromRaw index: Int) -> Int {
        Int(RawIndexMappings.shared.twistRawToSymmetryReduced[index])
    }

    @inline(__always)
    static subscript(symmetricTwistToRaw index: Int) -> Int {
        Int(RawIndexMappings.shared.twistSymmetryReducedToRaw[index])
    }

    @inline(__always)
    static subscript(mPermInv index: Int) -> Int {
        Int(RawIndexMappings.shared.middleSlicePermutationInverse[index])
    }

    @inline(__always)
    static subscript(perm2CombP index: Int) -> Int {
        Int(RawIndexMappings.shared.permutationToCornerCombinationParity[index])
    }
}
