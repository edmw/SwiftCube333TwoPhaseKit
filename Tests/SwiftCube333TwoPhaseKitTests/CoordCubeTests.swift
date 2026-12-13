// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct CoordCubeTests {

    @Test func testInitial() {
        let cube = CoordCube()
        #expect(cube.twist == 0)
        #expect(cube.flip == 0)
        #expect(cube.tsym == 0)
        #expect(cube.fsym == 0)
        #expect(cube.slice == 0)
        #expect(cube.prun == 0)
        #expect(cube.twistc == 0)
        #expect(cube.flipc == 0)
    }

    @Test func testSetAndCopy() {
        let cube1 = CoordCube()
        cube1.twist = 5
        cube1.flip = 12
        cube1.tsym = 1
        cube1.fsym = 2
        cube1.slice = 3
        cube1.prun = 7
        cube1.twistc = 4
        cube1.flipc = 9

        let cube2 = CoordCube()
        cube2.set(from: cube1)

        #expect(cube2.twist == cube1.twist)
        #expect(cube2.flip == cube1.flip)
        #expect(cube2.tsym == cube1.tsym)
        #expect(cube2.fsym == cube1.fsym)
        #expect(cube2.slice == cube1.slice)
        #expect(cube2.prun == cube1.prun)
        #expect(cube2.twistc == cube1.twistc)
        #expect(cube2.flipc == cube1.flipc)
    }

}
