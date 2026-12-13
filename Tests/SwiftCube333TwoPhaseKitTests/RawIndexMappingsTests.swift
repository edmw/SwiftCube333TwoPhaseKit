// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

struct RawIndexMappingsTests {

    @Test func testFlipS2RChecksum() {
        let table = RawIndexMappings.shared.flipSymmetryReducedToRaw
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 2742835394,
            "not matching crc checksum over flipS2R values"
        )
    }

    @Test func testFlipR2SChecksum() {
        let table = RawIndexMappings.shared.flipRawToSymmetryReduced
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 1979400354,
            "not matching crc checksum over flipR2S values"
        )
    }

    @Test func testSymStateFlipChecksum() {
        let table = RawIndexMappings.shared.flipSymmetryState
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 2327056887,
            "not matching crc checksum over symStateFlip values"
        )
    }

    @Test func testTwistS2RChecksum() {
        let table = RawIndexMappings.shared.twistSymmetryReducedToRaw
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 508827525,
            "not matching crc checksum over twistS2R values"
        )
    }

    @Test func testTwistR2SChecksum() {
        let table = RawIndexMappings.shared.twistRawToSymmetryReduced
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 1202938405,
            "not matching crc checksum over twistR2S values"
        )
    }

    @Test func testSymStateTwistChecksum() {
        let table = RawIndexMappings.shared.twistSymmetryState
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 324818496,
            "not matching crc checksum over symStateTwist values"
        )
    }

    @Test func testEPermS2RChecksum() {
        let table = RawIndexMappings.shared.edgePermutationSymmetryReducedToRaw
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 4005981828,
            "not matching crc checksum over ePermS2R values"
        )
    }

    @Test func testEPermR2SChecksum() {
        let table = RawIndexMappings.shared.edgePermutationRawToSymmetryReduced
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 2267427252,
            "not matching crc checksum over ePermR2S values"
        )
    }

    @Test func testSymStatePermChecksum() {
        let table = RawIndexMappings.shared.permutationSymmetryState
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 1450352672,
            "not matching crc checksum over symStatePerm values"
        )
    }

    @Test func testPerm2CombPChecksum() {
        let table = RawIndexMappings.shared.permutationToCornerCombinationParity
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 372316736,
            "not matching crc checksum over perm2CombP values"
        )
    }

    @Test func testPermInvEdgeSymChecksum() {
        let table = RawIndexMappings.shared.edgePermutationInverseUnderSymmetry
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 3135668296,
            "not matching crc checksum over permInvEdgeSym values"
        )
    }

    @Test func testMPermInvPChecksum() {
        let table = RawIndexMappings.shared.middleSlicePermutationInverse
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 4287596672,
            "not matching crc checksum over mPermInv values"
        )
    }

    @Test func testFlipS2RFChecksum() {
        let table = RawIndexMappings.shared.flipSymmetryReducedToRawFull
        let checksum = CRC32.compute(table.data)
        #expect(
            checksum == 2849327196,
            "not matching crc checksum over flipS2RF values"
        )
    }

    @Test func testFlipS2RFSamples() {
        let samples = [
            (1924, 1866), (1911, 1504), (1418, 1231), (1130, 1048),
            (2490, 1400), (508, 1163), (1850, 1213), (1336, 377),
            (1052, 1733), (2506, 1405), (2165, 1960), (2109, 1325),
            (1523, 796), (615, 1188), (1455, 740), (2619, 1916),
            (2046, 683), (300, 1413), (2633, 1918), (795, 625),
        ]
        for (i, expected_value) in samples {
            let value = RawIndexMappings.shared.flipSymmetryReducedToRawFull[i]
            #expect(
                value == expected_value,
                "unexpected FlipS2RF value at index \(i)"
            )
        }
    }
}
