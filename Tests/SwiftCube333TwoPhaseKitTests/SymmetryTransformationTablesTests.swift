// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

struct SymmetryTransformationTablesTests {

    @Test func testSymmetryMovementTransformation() {
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        let ccv = [
            [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17],
            [0, 1, 2, 15, 16, 17, 3, 4, 5, 9, 10, 11, 6, 7, 8, 12, 13, 14],
            [0, 1, 2, 12, 13, 14, 15, 16, 17, 9, 10, 11, 3, 4, 5, 6, 7, 8],
            [0, 1, 2, 6, 7, 8, 12, 13, 14, 9, 10, 11, 15, 16, 17, 3, 4, 5],
            [2, 1, 0, 14, 13, 12, 8, 7, 6, 11, 10, 9, 5, 4, 3, 17, 16, 15],
            [2, 1, 0, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3],
            [2, 1, 0, 5, 4, 3, 17, 16, 15, 11, 10, 9, 14, 13, 12, 8, 7, 6],
            [2, 1, 0, 8, 7, 6, 5, 4, 3, 11, 10, 9, 17, 16, 15, 14, 13, 12],
            [9, 10, 11, 12, 13, 14, 6, 7, 8, 0, 1, 2, 3, 4, 5, 15, 16, 17],
            [9, 10, 11, 15, 16, 17, 12, 13, 14, 0, 1, 2, 6, 7, 8, 3, 4, 5],
            [9, 10, 11, 3, 4, 5, 15, 16, 17, 0, 1, 2, 12, 13, 14, 6, 7, 8],
            [9, 10, 11, 6, 7, 8, 3, 4, 5, 0, 1, 2, 15, 16, 17, 12, 13, 14],
            [11, 10, 9, 5, 4, 3, 8, 7, 6, 2, 1, 0, 14, 13, 12, 17, 16, 15],
            [11, 10, 9, 17, 16, 15, 5, 4, 3, 2, 1, 0, 8, 7, 6, 14, 13, 12],
            [11, 10, 9, 14, 13, 12, 17, 16, 15, 2, 1, 0, 5, 4, 3, 8, 7, 6],
            [11, 10, 9, 8, 7, 6, 14, 13, 12, 2, 1, 0, 17, 16, 15, 5, 4, 3],
        ]

        for i in 0..<16 {
            for j in 0..<18 {
                #expect(
                    symmetryTransformationTables.symmetryMovementTransformation[i][j] == ccv[i][j],
                    "unexpected symmetry movement transformation value at index [\(i), \(j)]")
            }
        }
    }

    @Test func testUDSymmetryMovementTransformation() {
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        let ccv = [
            [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17],
            [0, 1, 2, 9, 3, 5, 6, 7, 4, 8, 16, 17, 10, 11, 12, 13, 14, 15],
            [0, 1, 2, 8, 9, 5, 6, 7, 3, 4, 14, 15, 16, 17, 10, 11, 12, 13],
            [0, 1, 2, 4, 8, 5, 6, 7, 9, 3, 12, 13, 14, 15, 16, 17, 10, 11],
            [2, 1, 0, 8, 4, 7, 6, 5, 3, 9, 15, 14, 13, 12, 11, 10, 17, 16],
            [2, 1, 0, 9, 8, 7, 6, 5, 4, 3, 17, 16, 15, 14, 13, 12, 11, 10],
            [2, 1, 0, 3, 9, 7, 6, 5, 8, 4, 11, 10, 17, 16, 15, 14, 13, 12],
            [2, 1, 0, 4, 3, 7, 6, 5, 9, 8, 13, 12, 11, 10, 17, 16, 15, 14],
            [5, 6, 7, 8, 4, 0, 1, 2, 3, 9, 14, 15, 12, 13, 10, 11, 16, 17],
            [5, 6, 7, 9, 8, 0, 1, 2, 4, 3, 16, 17, 14, 15, 12, 13, 10, 11],
            [5, 6, 7, 3, 9, 0, 1, 2, 8, 4, 10, 11, 16, 17, 14, 15, 12, 13],
            [5, 6, 7, 4, 3, 0, 1, 2, 9, 8, 12, 13, 10, 11, 16, 17, 14, 15],
            [7, 6, 5, 3, 4, 2, 1, 0, 8, 9, 11, 10, 13, 12, 15, 14, 17, 16],
            [7, 6, 5, 9, 3, 2, 1, 0, 4, 8, 17, 16, 11, 10, 13, 12, 15, 14],
            [7, 6, 5, 8, 9, 2, 1, 0, 3, 4, 15, 14, 17, 16, 11, 10, 13, 12],
            [7, 6, 5, 4, 8, 2, 1, 0, 9, 3, 13, 12, 15, 14, 17, 16, 11, 10],
        ]

        for i in 0..<16 {
            for j in 0..<18 {
                #expect(
                    symmetryTransformationTables.udSymmetryMovementTransformation[i][j]
                        == ccv[i][j],
                    "unexpected ud symmetry movement transformation value at index [\(i), \(j)]")
            }
        }
    }

    @Test func testCompactSymmetryMovementTransformation() {
        let ccv = [
            [0, 0, 2, 2, 9, 9, 11, 11, 1, 1, 1, 1, 10, 10, 10, 10, 2, 2],
            [0, 0, 11, 11, 9, 9, 3, 12, 14, 5, 12, 3, 5, 14, 4, 13, 13, 4],
            [13, 4, 4, 13, 5, 14, 12, 3, 14, 5, 3, 12, 6, 15, 8, 17, 6, 15],
            [8, 17, 7, 16, 7, 16, 7, 16, 7, 16, 8, 17, 6, 15, 8, 17, 6, 15],
            [9, 9, 11, 11, 0, 0, 2, 2, 10, 10, 10, 10, 1, 1, 1, 1, 11, 11],
            [9, 9, 2, 2, 0, 0, 12, 3, 5, 14, 3, 12, 14, 5, 13, 4, 4, 13],
            [4, 13, 13, 4, 14, 5, 3, 12, 5, 14, 12, 3, 15, 6, 17, 8, 15, 6],
            [17, 8, 16, 7, 16, 7, 16, 7, 16, 7, 17, 8, 15, 6, 17, 8, 15, 6],
        ]

        for i in 0..<8 {
            for j in 0..<18 {
                #expect(
                    CubieCube[compactSymmetricMovementTransformation: i * 18 + j] == ccv[i][j],
                    "unexpected compact symmetry movement transformation value at index [\(i), \(j)]")
            }
        }
    }

    @Test func testMovementSelfSymmetry() {
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        let ccv = [
            281474976710671,
            281474976710911,
            281474976710671,
            281475111060481,
            281475656324161,
            281475111060481,
            290305429471489,
            431592673644817,
            290305429471489,
            281474976710671,
            281474976710911,
            281474976710671,
            281475111060481,
            281475656324161,
            281475111060481,
            290305429471489,
            431592673644817,
            290305429471489,
        ]

        for i in 0..<18 {
            #expect(
                symmetryTransformationTables.movementSelfSymmetry[i] == ccv[i],
                "unexpected movement self symmetry value at index [\(i)]")
        }
    }

    @Test func testSymmetryMovementProhibitions() {
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        let ccv = [
            0, 258496, 258048, 229376, 162052, 260100, 247844, 231876, 32256,
            261632, 232960, 233408, 151328, 262080, 261632, 232960, 229824,
            233408, 262080, 258496, 233408, 262080, 258496, 246240, 232960,
            261632, 258048, 229376, 229376, 249376, 261632, 258048, 258552,
            258104, 261688, 32312, 258104, 261688, 262136, 160056, 258048,
            261632, 262080, 28672, 258496, 258048, 261632, 163584,
        ]

        for i in 0..<18 {
            #expect(
                symmetryTransformationTables.symmetryMovementProhibitions[i] == ccv[i],
                "unexpected symmetry movement prohibitions value at index [\(i)]")
        }
    }
}
