// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum Math {

    // MARK: - Cubie Cube

    static func cornerMultiply(
        _ a: CubieCube,
        _ b: CubieCube,
        into result: CubieCube
    ) {
        for corner in 0..<8 {
            let positionFromB = Int(b.ca[corner] & 7)
            let oriA = Int(a.ca[positionFromB] >> 3)
            let oriB = Int(b.ca[corner] >> 3)
            let newPosition = a.ca[positionFromB] & 7
            let newTwist = ((oriA + oriB) % 3) << 3
            result.ca[corner] = newPosition | Int8(newTwist)
        }
    }

    static func cornerMultiplyFull(
        _ a: CubieCube,
        _ b: CubieCube,
        into result: CubieCube
    ) {
        for corner in 0..<8 {
            let positionFromB = Int(b.ca[corner] & 7)
            let oriA = Int(a.ca[positionFromB] >> 3)
            let oriB = Int(b.ca[corner] >> 3)
            var ori = oriA + (oriA < 3 ? oriB : 6 - oriB)
            ori = ori % 3 + ((oriA < 3) == (oriB < 3) ? 0 : 3)
            let newPosition = a.ca[positionFromB] & 7
            result.ca[corner] = newPosition | Int8(ori << 3)
        }
    }

    static func edgeMultiply(
        _ a: CubieCube,
        _ b: CubieCube,
        into result: CubieCube
    ) {
        for edge in 0..<12 {
            let index = Int(b.ea[edge] >> 1)
            let flip = b.ea[edge] & 1
            result.ea[edge] = a.ea[index] ^ flip
        }
    }

    static func cornerConjugate(
        _ a: CubieCube,
        _ index: Int,
        into result: CubieCube
    ) {
        let data = CubieCubeData.shared
        return cornerConjugate(
            on: a,
            symmetryIndex: index,
            into: result,
            tableOfCubeSymmetries: data.cubeSymmetry,
            mappingForSymmetryInverseComposition: data.symmetryInverseComposition
        )
    }

    static func cornerConjugate(
        on cubieCube: CubieCube,
        symmetryIndex: Int,
        into result: CubieCube,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) {
        let cubeSymmetry = tableOfCubeSymmetries[symmetryIndex]
        let inverseCubeSymmetry = tableOfCubeSymmetries[
            mappingForSymmetryInverseComposition[0][symmetryIndex]]
        for corner in 0..<8 {
            let sIndex = Int(cubeSymmetry.ca[corner] & 7)
            let oriA = inverseCubeSymmetry.ca[Int(cubieCube.ca[sIndex] & 7)] >> 3
            let oriB = cubieCube.ca[sIndex] >> 3
            let ori: Int8
            if oriA < 3 {
                ori = oriB
            } else {
                ori = (3 - oriB) % 3
            }
            let value = (inverseCubeSymmetry.ca[Int(cubieCube.ca[sIndex] & 7)] & 7) | Int8(ori << 3)
            result.ca[corner] = value
        }
    }

    static func edgeConjugate(
        _ a: CubieCube,
        _ symmetry: Int,
        into result: CubieCube
    ) {
        let data = CubieCubeData.shared
        return edgeConjugate(
            on: a,
            symmetryIndex: symmetry,
            into: result,
            tableOfCubeSymmetries: data.cubeSymmetry,
            mappingForSymmetryInverseComposition: data.symmetryInverseComposition
        )
    }

    static func edgeConjugate(
        on cubieCube: CubieCube,
        symmetryIndex: Int,
        into result: CubieCube,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) {
        let cubeSymmetry = tableOfCubeSymmetries[symmetryIndex]
        let inverseCubeSymmetry = tableOfCubeSymmetries[
            mappingForSymmetryInverseComposition[0][symmetryIndex]]
        for edge in 0..<12 {
            let sIndex = Int(cubeSymmetry.ea[edge] >> 1)
            let aIndex = Int(cubieCube.ea[sIndex] >> 1)
            let value =
                inverseCubeSymmetry.ea[aIndex] ^ (cubieCube.ea[sIndex] & 1) ^ (cubeSymmetry.ea[edge] & 1)
            result.ea[edge] = value
        }
    }

    // MARK: - Parity

    @inline(__always)
    static func getNParity(_ idx: Int, _ n: Int) -> Int {
        var index = idx
        var p = 0
        for i in stride(from: n - 2, through: 0, by: -1) {
            p ^= index % (n - i)
            index /= (n - i)
        }
        return p & 1
    }

    // MARK: Permutation

    static func setNPerm(arr: inout [Int8], idx: Int, n: Int, isEdge: Bool) {
        var val: UInt64 = 0xFEDCBA9876543210
        var extract: UInt64 = Math.extract(idx: idx, n: n)
        for i in 0..<n - 1 {
            let v = Int(extract & 0xF) << 2
            extract >>= 4
            arr[i] = Math.setVal(val0: Int(arr[i]), val: Int((val >> v) & 0xF), isEdge: isEdge)
            let m = UInt64((1 << v) - 1)
            val = (val & m) | ((val >> 4) & ~m)
        }
        arr[n - 1] = Math.setVal(val0: Int(arr[n - 1]), val: Int(val & 0xF), isEdge: isEdge)
    }

    static func getNPerm(arr: [Int8], n: Int, isEdge: Bool) -> Int {
        var idx = 0
        var val: UInt64 = 0xFEDCBA9876543210
        for i in 0..<n - 1 {
            let v = Math.getVal(val0: Int(arr[i]), isEdge: isEdge) << 2
            idx = (n - i) * idx + Int((val >> v) & 0xf)
            val -= 0x1111111111111110 << v
        }
        return idx
    }

    @inline(__always)
    private static func extract(idx: Int, n: Int) -> UInt64 {
        var extract: UInt64 = 0
        var index = idx
        for p in 2...n {
            extract = (extract << 4) | UInt64(index % p)
            index /= p
        }
        return extract
    }

    // MARK: Combination

    static func getCombination(_ arr: [Int8], _ mask: Int, _ isEdge: Bool) -> Int {
        let end = arr.count - 1
        var idxC = 0
        var r = 4
        for i in stride(from: end, through: 0, by: -1) {
            let perm = getVal(val0: Int(arr[i]), isEdge: isEdge)
            if (perm & 0xC) == mask {
                idxC += Math.binomialCoefficients[i][r]
                r -= 1
            }
        }
        return idxC
    }

    static func setCombination(_ arr: inout [Int8], _ idxCIn: Int, _ mask: Int, _ isEdge: Bool) {
        var idxC = idxCIn
        let end = arr.count - 1
        var r = 4
        var fill = end
        for i in stride(from: end, through: 0, by: -1) {
            if idxC >= Math.binomialCoefficients[i][r] {
                idxC -= Math.binomialCoefficients[i][r]
                r -= 1
                arr[i] = setVal(val0: Int(arr[i]), val: r | mask, isEdge: isEdge)
            } else {
                if (fill & 0xC) == mask {
                    fill -= 4
                }
                arr[i] = setVal(val0: Int(arr[i]), val: fill, isEdge: isEdge)
                fill -= 1
            }
        }
    }

    @inline(__always)
    static func setVal(val0: Int, val: Int, isEdge: Bool) -> Int8 {
        Int8(truncatingIfNeeded: isEdge ? (val << 1 | val0 & 1) : (val | val0 & ~7))
    }

    @inline(__always)
    static func getVal(val0: Int, isEdge: Bool) -> Int {
        isEdge ? val0 >> 1 : val0 & 7
    }

    // MARK: Static Tables

    static let binomialCoefficients: [[Int]] = [
        [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
        [1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
        [1, 2, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
        [1, 3, 3, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0],
        [1, 4, 6, 4, 1, 0, 0, 0, 0, 0, 0, 0, 0],
        [1, 5, 10, 10, 5, 1, 0, 0, 0, 0, 0, 0, 0],
        [1, 6, 15, 20, 15, 6, 1, 0, 0, 0, 0, 0, 0],
        [1, 7, 21, 35, 35, 21, 7, 1, 0, 0, 0, 0, 0],
        [1, 8, 28, 56, 70, 56, 28, 8, 1, 0, 0, 0, 0],
        [1, 9, 36, 84, 126, 126, 84, 36, 9, 1, 0, 0, 0],
        [1, 10, 45, 120, 210, 252, 210, 120, 45, 10, 1, 0, 0],
        [1, 11, 55, 165, 330, 462, 462, 330, 165, 55, 11, 1, 0],
        [1, 12, 66, 220, 495, 792, 924, 792, 495, 220, 66, 12, 1],
    ]
}
