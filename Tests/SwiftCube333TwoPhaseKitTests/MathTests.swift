// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct MathTests {

    // MARK: - Parity

    @Test(
        arguments: zip(
            [
                // minimal
                (0, 1), (0, 2), (1, 2),
                // small n
                (0, 3), (1, 3), (2, 3), (3, 3), (4, 3), (5, 3),
                (0, 4), (1, 4), (2, 4), (5, 4), (6, 4), (11, 4), (12, 4), (17, 4), (23, 4),
                // boundary checks
                (0, 5), (1, 5), (4, 5), (5, 5), (23, 5), (24, 5), (59, 5), (60, 5), (119, 5),
                // random large ranges
                (0, 6), (1, 6), (10, 6), (99, 6), (123, 6), (314, 6), (555, 6), (718, 6),
                // more
                (123456, 12), (39916799, 12), (10, 612),
            ],
            [
                0, 0, 1,
                0, 1, 1, 0, 0, 1,
                0, 1, 1, 1, 1, 0, 0, 1, 0,
                0, 1, 0, 1, 0, 1, 0, 0, 0,
                0, 1, 1, 0, 1, 0, 1, 0,
                0, 1, 1,
            ]
        )
    )
    func testGetNParity(arguments: (Int, Int), expected_result: Int) {
        let result = Math.getNParity(arguments.0, arguments.1)
        #expect(result == expected_result)
    }

    // MARK: - Value

    @Test(
        arguments: zip(
            [
                (0, false), (7, false), (8, false), (15, false),
                (2, true), (3, true), (127, true), (180, true),
                (255, false), (255, true),
                (-1, false), (-1, true), (-8, false), (-8, true),
                (-128, false), (-128, true),
            ],
            [
                0, 7, 0, 7, 1, 1, 63, 90, 7, 127,
                7, -1, 0, -4, 0, -64,
            ]
        )
    )
    func testGetVal(arguments: (Int, Bool), expected_result: Int) {
        let result = Math.getVal(val0: arguments.0, isEdge: arguments.1)
        #expect(result == expected_result)
    }

    @Test(
        arguments: zip(
            [
                (0, 3, true), (1, 3, true), (255, 3, true), (248, 3, true),
                (255, 5, false), (248, 5, false),
            ],
            [
                6, 7, 7, 6, -3, -3,
            ]
        )
    )
    func testSetVal(arguments: (Int, Int, Bool), expected_result: Int) {
        let result = Math.setVal(val0: arguments.0, val: arguments.1, isEdge: arguments.2)
        #expect(result == expected_result)
    }

    // MARK: - Permutation

    @Test(
        arguments: zip(
            [
                (false, [0, 1]), (false, [0, 2, 1]), (false, [-70, 24, 105]),
                (true, [6, 5, 2, 1]), (true, [8, 6, 4, 2, 0]), (true, [0, 2, 4, 6, 8]),
                (false, [-5, -7, -4, -3, -2, -8, -6]),
                (true, [7, 5, 15, 9, 3, 1, 13, 11]),
                (false, [2, 3, 8, 0, 9, 7, 6, 4, 1, 11, 5, 10]),
                (true, [0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 22, 20]),
            ],
            [
                0, 1, 4,
                23, 119, 0,
                2344,
                17215,
                87168704,
                1,
            ]
        )
    )
    func testGetNPerm(arguments: (Bool, [Int8]), expected_result: Int) {
        let idx = Math.getNPerm(arr: arguments.1, n: arguments.1.count, isEdge: arguments.0)
        #expect(idx == expected_result)
    }

    @Test(
        arguments: zip(
            [
                (0, false, [0, 0]), (0, false, [-1, -1]), (0, false, [127, -128]),
                (0, true, [-1, -1]), (0, true, [96, 82]), (0, true, [0, 0]),
                (118, false, [0, 0, 0, 0, 0]),
                (108, true, [96, 82, -53, 87, -29]),
                (0, false, [127, -128, -1, -8, 127, -128, -1, -8]),
                (34034, true, [96, 82, -53, 87, -29, -125, -99, 109]),
                (3628799, false, [96, 82, -53, 87, -29, -125, -99, 109, -56, 32]),
                (479001598, true, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]),
            ],
            [
                [0, 1], [-8, -7], [120, -127],
                [1, 3], [0, 2], [0, 2],
                [4, 3, 2, 0, 1],
                [8, 4, 1, 3, 7],
                [120, -127, -6, -5, 124, -123, -2, -1],
                [12, 10, 3, 9, 1, 7, 5, 15],
                [105, 88, -49, 86, -27, -124, -101, 106, -55, 32],
                [22, 20, 18, 16, 14, 12, 10, 8, 6, 4, 0, 2],
            ]
        )
    )
    func testSetNPerm(arguments: (Int, Bool, [Int8]), expected_result: [Int8]) {
        var array = arguments.2
        Math.setNPerm(arr: &array, idx: arguments.0, n: array.count, isEdge: arguments.1)
        #expect(array == expected_result)
    }

    // MARK: - Static Tables

    @Test func testBinomialCoefficients() {
        // This is the computation rule for the binomial coefficients. Instead
        // of calculating the values at runtime, we provide them statically
        // and test here whether they conform to the computation rule.
        var values: [[Int]] = Array(repeating: Array(repeating: 0, count: 13), count: 13)
        for i in 0..<13 {
            values[i][0] = 1
            values[i][i] = 1
            if i >= 1 {
                for j in 1..<i {
                    values[i][j] = values[i - 1][j - 1] + values[i - 1][j]
                }
            }
        }
        #expect(Math.binomialCoefficients == values)
    }

}
