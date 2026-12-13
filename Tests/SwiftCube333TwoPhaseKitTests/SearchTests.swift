// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

import Foundation
import Testing

@testable import SwiftCube333TwoPhaseKit

@Suite struct SearchTests {

    @Test func testSolutionSolved() {
        let givenFaceletsString = "UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB"
        let solver = Solver()
        let solution = try! solver.search(
            faceletString: givenFaceletsString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: []
        )
        let expectedSolution = ""
        #expect(solution == .success(solution: expectedSolution, duration: nil))
    }

    @Test func testSolution() {
        let givenFaceletsString = "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL"
        let solver = Solver()
        let solution = try! solver.search(
            faceletString: givenFaceletsString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: []
        )
        let expectedSolution = "R2 U2 B2 L2 F2 U' L2 R2 B2 R2 D B2 F L' F U2 F' R' D' L2 R'"
        #expect(solution == .success(solution: expectedSolution, duration: nil))
    }

    @Test func testSolutionAppendLength() {
        let givenFaceletsString = "DLBLUFFBDBUURRDRLUUULRFBLRDBDBFDBDLLLDRDLURRURFFBBFFUF"
        let solver = Solver()
        let solution = try! solver.search(
            faceletString: givenFaceletsString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: [.outputAppendLength]
        )
        let expectedSolution = "F' L' F R2 D' F R' F2 B R' L2 U' R2 F2 D2 R2 U2 R2 D' F2 U (21f)"
        #expect(solution == .success(solution: expectedSolution, duration: nil))
    }

    @Test func testSolutionWithSeparator() {
        let givenFaceletsString = "LDLUUDLRFUBBURRBRLUDRFFLBFUDURLDUDFDBBFLLRRBRDLUBBFFDF"
        let solver = Solver()
        let solution = try! solver.search(
            faceletString: givenFaceletsString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: [.outputSeparatePhases]
        )
        let expectedSolution = "F L' D2 F2 U2 F2 R U2 L' B2 R D2 F2 . D L2 R B2 D F L2"
        #expect(solution == .success(solution: expectedSolution, duration: nil))
    }

    @Test func testSolutionInverseSolution() {
        let givenFaceletsString = "RFRDURBUBLDUURFLFBRLDBFBLLFFDURDRRBLDFUBLRDUDFLFUBDULB"
        let solver = Solver()
        let solution = try! solver.search(
            faceletString: givenFaceletsString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: [.generateInverseSolution]
        )
        let expectedSolution = "U' B2 R2 B U2 L2 F2 R2 B' U2 L2 D2 R2 D' L D2 F R U' F2 D2"
        #expect(solution == .success(solution: expectedSolution, duration: nil))
    }

    @Test func testSolutionInverseSolutionWithSeparator() {
        let givenFaceletsString = "ULFRUDBBRBRUDRLFLDUUDFFBRRLFFDRDDFULBULFLDDBULBRFBUBLR"
        let solver = Solver()
        let solution = try! solver.search(
            faceletString: givenFaceletsString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: [.generateInverseSolution, .outputSeparatePhases]
        )
        let expectedSolution = "U' F2 U' L2 U B2 R2 U2 B2 R2 D' . R B2 F D' U' B L' B' U'"
        #expect(solution == .success(solution: expectedSolution, duration: nil))
    }

    @Test func testSolutionMinProbes() {
        let givenFaceletsString = "FUFRULLRRFFUBRULLRBDUDFUURDBFFDDBLDDRBULLFBBRLFDRBUBLD"
        let solver = Solver()
        let solution = try! solver.search(
            faceletString: givenFaceletsString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 0,
            options: [.outputAppendLength]
        )
        let expectedSolution = "D B R D' F U' R F D F R2 U2 F R2 F' L2 F B' R2 L2 B2 (21f)"
        #expect(solution == .success(solution: expectedSolution, duration: nil))
        let shorterSolution = try! solver.search(
            faceletString: givenFaceletsString,
            maxDepth: 21,
            probeMax: 100_000_000,
            probeMin: 10_000,
            options: [.outputAppendLength]
        )
        let expectedShorterSolution = "R L' D' F2 R2 L2 F U' D' R' U R2 B2 U2 F2 R' B2 U2 L' (19f)"
        #expect(shorterSolution == .success(solution: expectedShorterSolution, duration: nil))
    }

    // MARK: - Error Paths

    @Test func testSearchWithFaceletStringOfWrongLength() {
        let solver = Solver()
        // 53 characters instead of the required 54.
        let faceletString = "UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBB"

        do {
            _ = try solver.search(
                faceletString: faceletString,
                maxDepth: 21,
                probeMax: 100_000_000,
                probeMin: 0,
                options: []
            )
            Issue.record("Expected SolverError to be thrown")
        } catch let error as SolverError {
            #expect(error == .invalidFaceletStringLength(expected: 54, actual: 53))
        } catch {
            Issue.record("Expected SolverError, got \(error)")
        }
    }

    @Test func testSearchWithInvalidFaceletCharacter() {
        let solver = Solver()
        // 'X' at index 51 is not a valid facelet character.
        let faceletString = "UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBXBB"

        do {
            _ = try solver.search(
                faceletString: faceletString,
                maxDepth: 21,
                probeMax: 100_000_000,
                probeMin: 0,
                options: []
            )
            Issue.record("Expected SolverError to be thrown")
        } catch let error as SolverError {
            #expect(error == .invalidFaceletString("invalid character at index 51"))
        } catch {
            Issue.record("Expected SolverError, got \(error)")
        }
    }

    @Test func testSearchWithInvalidFaceletStickerCounts() {
        let solver = Solver()
        // All characters are valid, but the string holds eight U and ten R
        // stickers instead of nine per color.
        let faceletString = "RUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB"

        do {
            _ = try solver.search(
                faceletString: faceletString,
                maxDepth: 21,
                probeMax: 100_000_000,
                probeMin: 0,
                options: []
            )
            Issue.record("Expected SolverError to be thrown")
        } catch let error as SolverError {
            #expect(error == .invalidFaceletString("invalid string"))
        } catch {
            Issue.record("Expected SolverError, got \(error)")
        }
    }

    @Test func testSearchWithFlippedEdge() {
        let solver = Solver()
        // The two stickers of the UF edge (U8 and F2) are swapped,
        // which flips that edge.
        let faceletString = "UUUUUUUFURRRRRRRRRFUFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB"

        do {
            _ = try solver.search(
                faceletString: faceletString,
                maxDepth: 21,
                probeMax: 100_000_000,
                probeMin: 0,
                options: []
            )
            Issue.record("Expected SolverError to be thrown")
        } catch let error as SolverError {
            #expect(error == .invalidEdgeOrientation)
        } catch {
            Issue.record("Expected SolverError, got \(error)")
        }
    }

    @Test func testSearchWithTwistedCorner() {
        let solver = Solver()
        // The URF corner is rotated in place, which twists it.
        let faceletString = "UUUUUUUURFRRRRRRRRFFUFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB"

        do {
            _ = try solver.search(
                faceletString: faceletString,
                maxDepth: 21,
                probeMax: 100_000_000,
                probeMin: 0,
                options: []
            )
            Issue.record("Expected SolverError to be thrown")
        } catch let error as SolverError {
            #expect(error == .invalidCornerOrientation)
        } catch {
            Issue.record("Expected SolverError, got \(error)")
        }
    }

    @Test func testSearchWithIncompatiblePermutationParity() {
        let solver = Solver()
        // The stickers R2 and F2 are swapped, which permutes two edges
        // without a matching corner permutation.
        let faceletString = "UUUUUUUUURFRRRRRRRFRFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB"

        do {
            _ = try solver.search(
                faceletString: faceletString,
                maxDepth: 21,
                probeMax: 100_000_000,
                probeMin: 0,
                options: []
            )
            Issue.record("Expected SolverError to be thrown")
        } catch let error as SolverError {
            #expect(error == .incompatiblePermutationParity)
        } catch {
            Issue.record("Expected SolverError, got \(error)")
        }
    }

}
