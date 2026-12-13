// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct MoveTests {

    @Test func testIndexMatchesRawValue() {
        for move in Move.allCases {
            #expect(move.index == Int(move.rawValue))
        }
    }

    @Test func testInitWithIndex() {
        for index in 0..<18 {
            #expect(Move(index: index) == Move(rawValue: UInt8(index)))
        }
    }

    @Test func testInitWithIndexRejectsOutOfBoundsValues() {
        for index in [Int.min, -1, 18, 19, Int.max] {
            #expect(Move(index: index) == nil)
        }
    }

    @Test func testAllCases() {
        #expect(Move.allCases.count == 18)
        #expect(Set(Move.allCases.map(\.index)) == Set(0..<18))
    }

    @Test func testDescription() {
        let expectedDescriptions = [
            "U", "U2", "U'",
            "R", "R2", "R'",
            "F", "F2", "F'",
            "D", "D2", "D'",
            "L", "L2", "L'",
            "B", "B2", "B'",
        ]
        for (index, expected) in expectedDescriptions.enumerated() {
            #expect(Move(rawValue: UInt8(index))?.description == expected)
        }
    }

}
