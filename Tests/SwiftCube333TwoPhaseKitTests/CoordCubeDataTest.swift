// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct CoordCubeDataTests {

    @Test func testCornerPermutationAfterMoveChecksum() {
        let table = CoordCubeData.shared.cornerPermutationAfterMove
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 4011041984,
            "not matching crc checksum over cornerPermutationAfterMove table"
        )
    }

    @Test func testEdgePermutationAfterMoveChecksum() {
        let table = CoordCubeData.shared.edgePermutationAfterMove
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 393259439,
            "not matching crc checksum over edgePermutationAfterMove table")
    }

    @Test func testMiddleSlicePermutationAfterMoveChecksum() {
        let table = CoordCubeData.shared.middleSlicePermutationAfterMove
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 30648682,
            "not matching crc checksum over middleSlicePermutationAfterMove table"
        )
    }

    @Test func testMiddleSlicePermutationSymmetryConjugateChecksum() {
        let table = CoordCubeData.shared.middleSlicePermutationSymmetryConjugate
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 503429697,
            "not matching crc checksum over middleSlicePermutationSymmetryConjugate table"
        )
    }

    @Test func testCornerCombinationWithParityAfterMoveChecksum() {
        let table = CoordCubeData.shared.cornerCombinationWithParityAfterMove
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 4151911906,
            "not matching crc checksum over cornerCombinationWithParityAfterMove table"
        )
    }

    @Test func testCornerCombinationWithParitySymmetryConjugateChecksum() {
        let table = CoordCubeData.shared.cornerCombinationWithParitySymmetryConjugate
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 48120535,
            "not matching crc checksum over cornerCombinationWithParitySymmetryConjugate table"
        )
    }

    @Test func testEdgeOrientationAfterMoveChecksum() {
        let table = CoordCubeData.shared.edgeOrientationAfterMove
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 4087608003,
            "not matching crc checksum over edgeOrientationAfterMove table"
        )
    }

    @Test func testCornerOrientationAfterMoveChecksum() {
        let table = CoordCubeData.shared.cornerOrientationAfterMove
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 2390916772,
            "not matching crc checksum over cornerOrientationAfterMove table"
        )
    }

    @Test func testUDSlicePositionAfterMoveChecksum() {
        let table = CoordCubeData.shared.udSlicePositionAfterMove
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 1055180338,
            "not matching crc checksum over udSlicePositionAfterMove table"
        )
    }

    @Test func testUDSliceSymmetryConjugateChecksum() {
        let table = CoordCubeData.shared.udSliceSymmetryConjugate
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 412364118,
            "not matching crc checksum over udSliceSymmetryConjugate table"
        )
    }

    @Test func testMiddleSliceAndCornerPermutationPruningChecksum() {
        let table = CoordCubeData.shared.middleSliceAndCornerPermutationPruning
        let checksum = CRC32.compute64(table.data)
        #expect(
            checksum == 3437842186,
            "not matching crc checksum over middleSliceAndCornerPermutationPruning table"
        )
    }

    @Test func testEdgePermutationAndCornerCombinationPruningChecksum() {
        let table = CoordCubeData.shared.edgePermutationAndCornerCombinationPruning
        let checksum = CRC32.compute64(table.data)
        #expect(
            checksum == 1803880800,
            "not matching crc checksum over edgePermutationAndCornerCombinationPruning table"
        )
    }

    @Test func testUDSliceAndCornerOrientationPruningChecksum() {
        let table = CoordCubeData.shared.udSliceAndCornerOrientationPruning
        let checksum = CRC32.compute64(table.data)
        #expect(
            checksum == 2717150181,
            "not matching crc checksum over udSliceAndCornerOrientationPruning table"
        )
    }

    @Test func testUDSliceAndEdgeOrientationPruningChecksum() {
        let table = CoordCubeData.shared.udSliceAndEdgeOrientationPruning
        let checksum = CRC32.compute64(table.data)
        #expect(
            checksum == 553437330,
            "not matching crc checksum over udSliceAndEdgeOrientationPruning table"
        )
    }

    @Test func testCornerOrientationAndEdgeOrientationPruningChecksum() {
        let table = CoordCubeData.shared.cornerOrientationAndEdgeOrientationPruning
        let checksum = CRC32.compute64(table!.data)
        #expect(
            checksum == 3200773064,
            "not matching crc checksum over cornerOrientationAndEdgeOrientationPruning table"
        )
    }
}
