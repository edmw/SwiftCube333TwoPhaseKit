// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@Test func testCRC32withListOfIntAnd4SignificantBytes() {
    let data: [Int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
    #expect(CRC32.compute64(data) == 1199767583)
    let data2: [Int] = [0, 0x1234, 2, 0x12345, 4, -123456, 6, -9876543, 8, 9]
    #expect(CRC32.compute64(data2) == 1689801156)
}
