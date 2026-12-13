// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct SearchStateTests {

    @Test func testInit() {
        let cubieString =
            "|0 0|1 0|2 0|3 0|4 0|5 0|6 0|7 0|"
            + "|0 0|1 0|2 0|3 0|4 0|5 0|6 0|7 0|8 0|9 0|10 0|11 0|"
        let coordString = "|0,0|0,0|0|0|0,0|"

        let searchState = SolverState(maxDepth: 21, probeMax: 100_000_000, probeMin: 0)
        #expect(searchState.solLen == 22)
        #expect(searchState.probe == 0)
        #expect(searchState.probeMax == 100_000_000)
        #expect(searchState.probeMin == 0)
        #expect(searchState.solution == nil)
        #expect(searchState.isRec == false)

        #expect(searchState.phase1Cubie.count == 21)
        for (i, cc) in searchState.phase1Cubie.enumerated() {
            #expect(cc.description == cubieString, "unexpected phase1 cubie cube at index \(i)")
        }
        #expect(searchState.nodeUD.count == 21)
        for (i, cc) in searchState.nodeUD.enumerated() {
            #expect(cc.description == coordString, "unexpected node UD coord cube at index \(i)")
        }
        #expect(searchState.nodeRL.count == 21)
        for (i, cc) in searchState.nodeRL.enumerated() {
            #expect(cc.description == coordString, "unexpected node RL coord cube at index \(i)")
        }
        #expect(searchState.nodeFB.count == 21)
        for (i, cc) in searchState.nodeFB.enumerated() {
            #expect(cc.description == coordString, "unexpected node FB coord cube at index \(i)")
        }
        #expect(searchState.urfCubieCube.count == 6)
        for (i, cc) in searchState.urfCubieCube.enumerated() {
            #expect(cc.description == cubieString, "unexpected urf cubie cube at index \(i)")
        }
        #expect(searchState.urfCoordCube.count == 6)
        for (i, cc) in searchState.urfCoordCube.enumerated() {
            #expect(cc.description == coordString, "unexpected urf coord cube at index \(i)")
        }
        #expect(searchState.preMoveCubes.count == 21)
        for (i, cc) in searchState.preMoveCubes.enumerated() {
            #expect(cc.description == cubieString, "unexpected pre move cubie cube at index \(i)")
        }
    }

    @Test func testPrepareSearch() {
        let cc = try! CubieCube.from("DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL")

        let searchState = SolverState(maxDepth: 21, probeMax: 100_000_000, probeMin: 0)
        searchState.prepare(for: cc)
        #expect(searchState.conjMask == 0)
        #expect(searchState.selfSym == 1)
        #expect(searchState.maxPreMoves == 20)
        let ccd = [
            "|4 2|6 0|7 0|0 0|2 1|3 1|5 0|1 2||10 1|11 0|3 1|0 0|9 0|6 0|5 1|4 1|8 0|1 1|7 0|2 1|",
            "|1 1|7 2|4 0|6 0|0 1|3 1|2 1|5 0||5 1|1 0|10 0|0 0|8 0|11 0|9 1|6 1|7 0|3 1|2 1|4 1|",
            "|3 0|0 2|4 0|5 0|6 0|2 0|7 2|1 2||0 0|6 1|5 1|4 0|8 0|9 0|10 1|11 0|2 1|1 1|3 0|7 1|",
            "|3 0|7 1|4 2|5 2|0 1|6 0|1 0|2 0||3 0|9 1|11 1|2 1|7 1|6 1|5 0|10 0|8 0|4 0|0 1|1 0|",
            "|4 2|0 2|6 2|5 2|2 0|7 0|3 0|1 1||3 0|1 0|10 1|9 1|11 1|0 1|7 1|8 0|4 0|6 1|2 0|5 0|",
            "|1 1|7 1|5 0|0 0|2 0|3 0|4 0|6 1||0 0|9 1|8 1|10 0|3 0|2 1|1 1|11 1|4 0|5 0|6 1|7 0|",
        ]
        #expect(searchState.urfCubieCube.count == 6)
        for (i, cc) in searchState.urfCubieCube.enumerated() {
            #expect(cc.description == ccd[i], "unexpected urf cubie cube at index \(i)")
        }
        let cocd = [
            "|23,3|208,6|420|7|385,1824|",
            "|94,3|145,2|461|8|1672,2129|",
            "|61,1|122,5|425|7|130,1888|",
            "|37,5|232,7|387|8|479,1257|",
            "|50,6|238,0|450|8|309,304|",
            "|61,6|194,3|456|8|133,1170|",
        ]
        #expect(searchState.urfCoordCube.count == 6)
        for (i, cc) in searchState.urfCoordCube.enumerated() {
            #expect(cc.description == cocd[i], "unexpected urf coord cube at index \(i)")
        }
    }

}
