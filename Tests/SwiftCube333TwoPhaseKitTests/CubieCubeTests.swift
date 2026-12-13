// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct CubieCubeTests {

    @Test func testIdentity() {
        let solved = CubieCube()
        let copy = CubieCube(copy: solved)

        Math.cornerMultiplyFull(copy, solved, into: copy)
        Math.edgeMultiply(copy, solved, into: copy)

        #expect(copy.ca == solved.ca, "Corner Identity Test failed")
        #expect(copy.ea == solved.ea, "Edge Identity Test failed")
    }

    @Test func testInverse() {
        let solved = CubieCube()
        let c = CubieCube(copy: solved)
        let cInv = CubieCube(copy: solved)

        cInv.invert()

        let prod = CubieCube()
        Math.cornerMultiplyFull(c, cInv, into: prod)
        Math.edgeMultiply(c, cInv, into: prod)

        #expect(prod.ca == solved.ca, "Corner Inverse Test failed")
        #expect(prod.ea == solved.ea, "Edge Inverse Test failed")
    }

    @Test func testSelfSymmetry() {
        let solved = CubieCube()
        let sym = solved.selfSymmetry()
        #expect(sym & 1 != 0, "SelfSymmetry Identity missing")
    }

    @Test(
        arguments: zip(
            [
                31, 123, 295, 383, 761, 1768, 2732,
            ],
            [
                (47, [0, 2, 4, 8, 14, 12, 10, 6, 16, 18, 20, 22]),
                (194, [0, 2, 6, 12, 4, 10, 8, 14, 16, 18, 20, 22]),
                (579, [0, 2, 12, 14, 4, 8, 10, 6, 16, 18, 20, 22]),
                (814, [0, 4, 2, 12, 14, 10, 6, 8, 16, 18, 20, 22]),
                (1341, [0, 4, 14, 2, 12, 8, 10, 6, 16, 18, 20, 22]),
                (5371, [2, 0, 8, 12, 14, 4, 10, 6, 16, 18, 20, 22]),
                (24463, [8, 12, 14, 10, 2, 0, 6, 4, 16, 18, 20, 22]),
            ]
        )
    )
    func testSetEdgePermutation8(arguments: Int, expected_result: (Int, [Int8])) {
        let rawIndexMappings = RawIndexMappings.shared

        let cc = CubieCube()
        let index = Int(rawIndexMappings.edgePermutationSymmetryReducedToRaw[arguments])
        #expect(index == expected_result.0)
        cc.setEdgePermutation8(for: index)
        #expect(cc.ea == expected_result.1)
    }

    @Test(
        arguments: zip(
            [
                ([0, 1, 4, 5, 2, 3, 6, 7], 10),
                ([0, 4, 5, 1, 6, 2, 3, 7], 29),
                ([0, 1, 4, 2, 3, 5, 6, 7], 3),
                ([0, 1, 2, 4, 5, 3, 6, 7], 6),
                ([0, 1, 4, 5, 2, 3, 6, 7], 10),
                ([0, 4, 1, 2, 5, 6, 3, 7], 18),
                ([4, 0, 5, 1, 2, 6, 3, 7], 24),
                ([4, 5, 6, 0, 1, 2, 7, 3], 55),
                ([0, 1, 4, 5, 6, 7, 2, 3], 56),
            ],
            [
                [0, 4, 1, 5, 2, 3, 6, 7],
                [4, 0, 5, 1, 6, 2, 3, 7],
                [0, 4, 1, 2, 3, 5, 6, 7],
                [0, 1, 4, 2, 5, 3, 6, 7],
                [0, 4, 1, 5, 2, 3, 6, 7],
                [4, 0, 1, 2, 5, 6, 3, 7],
                [4, 5, 0, 1, 2, 6, 3, 7],
                [0, 1, 4, 5, 6, 7, 2, 3],
                [0, 4, 1, 5, 6, 7, 2, 3],
            ]
        )
    )
    func testSetCornerCombination(arguments: ([Int8], Int), expected_result: [Int8]) {
        let cc = CubieCube()
        cc.ca = arguments.0
        cc.setCornerCombination(for: arguments.1)
        #expect(cc.ca == expected_result)
    }

    // MARK: - Verification

    @Test func testVerificationHasInvalidCornerOrientation() {
        let colorsWithInvalidCorner: [Color] = [
            .U, .U, .U, .U, .U, .U, .U, .U, .R,
            .F, .R, .R, .R, .R, .R, .R, .R, .R,
            .F, .F, .U, .F, .F, .F, .F, .F, .F,
            .D, .D, .D, .D, .D, .D, .D, .D, .D,
            .L, .L, .L, .L, .L, .L, .L, .L, .L,
            .B, .B, .B, .B, .B, .B, .B, .B, .B,
        ]
        let cc = CubieCube.from(colorsWithInvalidCorner)
        #expect(throws: CubeCubieError.invalidCornerOrientation.self) {
            try cc.verify()
        }
    }

    @Test func testVerificationHasInvalidEdgeOrientation() {
        let colorsWithInvalidEdge: [Color] = [
            .U, .U, .U, .U, .U, .U, .U, .F, .U,
            .R, .R, .R, .R, .R, .R, .R, .R, .R,
            .F, .U, .F, .F, .F, .F, .F, .F, .F,
            .D, .D, .D, .D, .D, .D, .D, .D, .D,
            .L, .L, .L, .L, .L, .L, .L, .L, .L,
            .B, .B, .B, .B, .B, .B, .B, .B, .B,
        ]
        let cc = CubieCube.from(colorsWithInvalidEdge)
        #expect(throws: CubeCubieError.invalidEdgeOrientation.self) {
            try cc.verify()
        }
    }

    @Test func testVerificationHasMissingOrDuplicateCorners() {
        let colorsWithDuplicateCorner: [Color] = [
            .U, .U, .U, .U, .U, .U, .U, .U, .U,
            .B, .R, .R, .R, .R, .R, .R, .R, .R,
            .F, .F, .R, .F, .F, .F, .F, .F, .F,
            .D, .D, .D, .D, .D, .D, .D, .D, .D,
            .L, .L, .L, .L, .L, .L, .L, .L, .L,
            .B, .B, .B, .B, .B, .B, .B, .B, .B,
        ]
        let cc = CubieCube.from(colorsWithDuplicateCorner)
        #expect(throws: CubeCubieError.missingOrDuplicateCorners.self) {
            try cc.verify()
        }
    }

    @Test func testVerificationHasMissingOrDuplicateEdges() {
        let colorsWithDuplicateEdge: [Color] = [
            .U, .U, .U, .U, .U, .U, .U, .U, .U,
            .R, .R, .R, .R, .R, .R, .R, .R, .R,
            .F, .R, .F, .F, .F, .F, .F, .F, .F,
            .D, .D, .D, .D, .D, .D, .D, .D, .D,
            .L, .L, .L, .L, .L, .L, .L, .L, .L,
            .B, .B, .B, .B, .B, .B, .B, .B, .B,
        ]
        let cc = CubieCube.from(colorsWithDuplicateEdge)
        #expect(throws: CubeCubieError.missingOrDuplicateEdges.self) {
            try cc.verify()
        }
    }

    @Test func testVerificationHasIncompatiblePermutationParity() {
        let colorsWithIncompatibleParity: [Color] = [
            .U, .U, .U, .U, .U, .U, .U, .U, .U,
            .R, .F, .R, .R, .R, .R, .R, .R, .R,
            .F, .R, .F, .F, .F, .F, .F, .F, .F,
            .D, .D, .D, .D, .D, .D, .D, .D, .D,
            .L, .L, .L, .L, .L, .L, .L, .L, .L,
            .B, .B, .B, .B, .B, .B, .B, .B, .B,
        ]
        let cc = CubieCube.from(colorsWithIncompatibleParity)
        #expect(throws: CubeCubieError.incompatiblePermutationParity.self) {
            try cc.verify()
        }
    }

    // MARK: - Facelets

    @Test func testInitFromFaceletString() {
        let faceletString1 = "UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB"
        let cc1 = try! CubieCube.from(faceletString1)
        let expectedDescription1: String =
            "|0 0|1 0|2 0|3 0|4 0|5 0|6 0|7 0|"
            + "|0 0|1 0|2 0|3 0|4 0|5 0|6 0|7 0|8 0|9 0|10 0|11 0|"
        #expect(cc1.description == expectedDescription1)

        let faceletString2 = "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL"
        let cc2 = try! CubieCube.from(faceletString2)
        let expectedDescription2 =
            "|4 2|6 0|7 0|0 0|2 1|3 1|5 0|1 2|"
            + "|10 1|11 0|3 1|0 0|9 0|6 0|5 1|4 1|8 0|1 1|7 0|2 1|"
        #expect(cc2.description == expectedDescription2)
    }

    @Test func testInitFromFaceletStringWithInvalidFaceletStringLength() {
        let shortString = "UUUUUUUUU"

        do {
            _ = try CubieCube.from(shortString)
            Issue.record("Expected CubeCubieError to be thrown")
        } catch let error as CubeCubieError {
            switch error {
            case .invalidFaceletStringLength(let expected, let actual):
                #expect(expected == 54)
                #expect(actual == 9)
            default:
                Issue.record("Expected invalidFaceletStringLength, got \(error)")
            }
        } catch {
            Issue.record("Expected CubeCubieError, got \(error)")
        }
    }

    @Test func testInitFromFaceletStringWithInvalidFaceletCharacter() {
        let invalidString = "UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBXBB"

        do {
            _ = try CubieCube.from(invalidString)
            Issue.record("Expected CubeCubieError to be thrown")
        } catch let error as CubeCubieError {
            switch error {
            case .invalidFaceletString(let message):
                #expect(message == "invalid character at index 51")
            default:
                Issue.record("Expected invalidFaceletString, got \(error)")
            }
        } catch {
            Issue.record("Expected CubeCubieError, got \(error)")
        }
    }

    @Test func testColorsFromFaceletString() {
        let faceletString = "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL"
        let f = try! CubieCube.colors(for: faceletString)
        #expect(
            f == [
                .D, .U, .U, .B, .U, .L, .D, .B, .F, .R, .B, .F, .R, .R, .U, .L, .L, .L,
                .B, .R, .D, .F, .F, .F, .B, .L, .U, .R, .D, .B, .F, .D, .F, .D, .R, .F,
                .R, .U, .L, .B, .L, .U, .F, .D, .U, .R, .R, .B, .L, .B, .D, .U, .D, .L,
            ])
    }

}
