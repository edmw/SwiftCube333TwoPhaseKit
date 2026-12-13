// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum Phase2PreResult {
    case foundOrLimitReached
    case nextPower
    case nextAxis
}

internal extension Solver {

    // swiftlint: disable function_body_length cyclomatic_complexity
    func initPhase2Pre(_ state: SolverState, _ options: SolverOptions) -> Phase2PreResult {
        let data = CoordCubeData.shared
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        state.isRec = false

        // check probe limit
        if state.probe >= (state.solution == nil ? state.probeMax : state.probeMin) {
            return .foundOrLimitReached
        }
        state.probe += 1

        // apply phase-1 moves (only the new ones up to depth1)
        var i = state.valid1
        while i < state.depth1 {
            Math.cornerMultiply(
                state.phase1Cubie[i], CubieCube[cubeMovement: state.move[i]],
                into: state.phase1Cubie[i + 1], )
            Math.edgeMultiply(
                state.phase1Cubie[i], CubieCube[cubeMovement: state.move[i]],
                into: state.phase1Cubie[i + 1], )
            i += 1
        }
        state.valid1 = state.depth1

        // extract permutation / symmetry values
        var p2corn = state.phase1Cubie[state.depth1].getSymmetricCornerPermutationIndex()
        var p2csym = p2corn & 0xf
        p2corn >>= 4

        var p2edge = state.phase1Cubie[state.depth1].getSymmetricEdgePermutation8Index()
        var p2esym = p2edge & 0xf
        p2edge >>= 4

        var p2mid = state.phase1Cubie[state.depth1].getMiddleSlicePermutationIndex()

        var edgei = CubieCube.getInversePermutationSymmetry(
            index: p2edge, symmetry: p2esym, isCorner: false, )
        var corni = CubieCube.getInversePermutationSymmetry(
            index: p2corn, symmetry: p2csym, isCorner: true, )

        let lastMove = state.depth1 == 0 ? -1 : state.move[state.depth1 - 1]
        let lastPre = state.preMoveLen == 0 ? -1 : state.preMoves[state.preMoveLen - 1]

        var ret = 0
        let p2switchMax = (state.preMoveLen == 0 ? 1 : 2) * (state.depth1 == 0 ? 1 : 2)

        var p2switch = 0
        var p2switchMask = (1 << p2switchMax) - 1

        while p2switch < p2switchMax {
            // if the bit is set, process this p2switch
            if ((p2switchMask >> p2switch) & 1) != 0 {
                p2switchMask &= ~(1 << p2switch)

                ret = initPhase2(
                    state,
                    options,
                    p2corn, p2csym,
                    p2edge, p2esym,
                    p2mid, edgei, corni, )

                if ret == 0 || ret > 2 {
                    break
                } else if ret == 2 {
                    // java: p2switchMask &= 0x4 << p2switch; — same semantics here
                    p2switchMask &= (0x4 << p2switch)
                }
            }

            if p2switchMask == 0 {
                break
            }

            // transformation step: either backwards through the last move, or backwards through the pre-move
            if (p2switch & 1) == 0 && state.depth1 > 0 {
                // apply inverse of lastMove in UD-coordinates
                let m = MovePruning[mapFromStandardIndexToUDMove: (lastMove / 3) * 3 + 1].index
                // adjust stored last move to reflect the transform (as in Java)
                state.move[state.depth1 - 1] =
                    MovePruning[mapToStandardFromUDMoveIndex: m].index * 2 - state.move[state.depth1 - 1]

                // update p2mid, p2corn/p2csym, p2edge/p2esym and inverses
                p2mid = Int(data.middleSlicePermutationAfterMove[p2mid, m])
                p2corn = Int(
                    data.cornerPermutationAfterMove[
                        p2corn,
                        symmetryTransformationTables.udSymmetryMovementTransformation[p2csym][m], ])
                p2csym = CubieCube[multiplyLeftSymmetry: (p2corn & 0xF), withRightSymmetry: p2csym]
                p2corn >>= 4

                p2edge = Int(
                    data.edgePermutationAfterMove[
                        p2edge,
                        symmetryTransformationTables.udSymmetryMovementTransformation[p2esym][m], ])
                p2esym = CubieCube[multiplyLeftSymmetry: (p2edge & 0xF), withRightSymmetry: p2esym]
                p2edge >>= 4

                corni = CubieCube.getInversePermutationSymmetry(
                    index: p2corn, symmetry: p2csym, isCorner: true, )
                edgei = CubieCube.getInversePermutationSymmetry(
                    index: p2edge, symmetry: p2esym, isCorner: false, )
            } else if state.preMoveLen > 0 {
                // apply inverse of last pre-move
                let m = MovePruning[mapFromStandardIndexToUDMove: (lastPre / 3) * 3 + 1].index
                state.preMoves[state.preMoveLen - 1] =
                    MovePruning[mapToStandardFromUDMoveIndex: m].index * 2
                    - state.preMoves[state.preMoveLen - 1]

                p2mid = Int(
                    CubieCube[
                        mPermInv: Int(
                            data.middleSlicePermutationAfterMove[
                                CubieCube[mPermInv: p2mid],
                                m, ])])

                p2corn = Int(
                    data.cornerPermutationAfterMove[
                        corni >> 4,
                        symmetryTransformationTables.udSymmetryMovementTransformation[corni & 0xf][
                            m], ])
                corni =
                    (p2corn & ~0xf)
                    | CubieCube[multiplyLeftSymmetry: (p2corn & 0xF), withRightSymmetry: (corni & 0xF)]
                p2corn = CubieCube.getInversePermutationSymmetry(
                    index: corni >> 4, symmetry: corni & 0xf, isCorner: true, )
                p2csym = p2corn & 0xf
                p2corn >>= 4

                p2edge = Int(
                    data.edgePermutationAfterMove[
                        edgei >> 4,
                        symmetryTransformationTables.udSymmetryMovementTransformation[edgei & 0xf][
                            m], ])
                edgei =
                    (p2edge & ~0xf)
                    | CubieCube[multiplyLeftSymmetry: (p2edge & 0xF), withRightSymmetry: (edgei & 0xF)]
                p2edge = CubieCube.getInversePermutationSymmetry(
                    index: edgei >> 4, symmetry: edgei & 0xf, isCorner: false, )
                p2esym = p2edge & 0xf
                p2edge >>= 4
            }

            p2switch += 1
        }

        // restore original lastMove / lastPre in arrays
        if state.depth1 > 0 {
            state.move[state.depth1 - 1] = lastMove
        }
        if state.preMoveLen > 0 {
            state.preMoves[state.preMoveLen - 1] = lastPre
        }

        return ret == 0 ? .foundOrLimitReached : .nextAxis
    }
    // swiftlint: enable function_body_length cyclomatic_complexity

    // swiftlint: disable function_body_length function_parameter_count
    @discardableResult
    func initPhase2(
        _ state: SolverState,
        _ options: SolverOptions,
        _ p2corn: Int,
        _ p2csym: Int,
        _ p2edge: Int,
        _ p2esym: Int,
        _ p2mid: Int,
        _ edgei: Int,
        _ corni: Int,
    ) -> Int {
        let cod = CoordCubeData.shared
        let cud = CubieCubeData.shared

        // compute pruning values
        let idx1a = CubieCube[perm2CombP: corni >> 4] & 0xFF
        let idx1b = Int(cud.symmetryInverseComposition[edgei & 0xf][corni & 0xf])
        let index1 =
            (edgei >> 4) * Constants.numberOfCombinationIndexes
            + Int(cod.cornerCombinationWithParitySymmetryConjugate[idx1a, idx1b])
        let prun1 = CoordCube.getPruning(cod.edgePermutationAndCornerCombinationPruning, index1)

        let idx2a = CubieCube[perm2CombP: p2corn] & 0xFF
        let idx2b = Int(cud.symmetryInverseComposition[p2esym][p2csym])
        let index2 =
            p2edge * Constants.numberOfCombinationIndexes
            + Int(cod.cornerCombinationWithParitySymmetryConjugate[idx2a, idx2b])
        let prun2 = CoordCube.getPruning(cod.edgePermutationAndCornerCombinationPruning, index2)

        let index3 =
            p2corn * RawIndexMappings.numberOfMiddleSlicePermutationIndexes
            + Int(cod.middleSlicePermutationSymmetryConjugate[p2mid, p2csym])
        let prun3 = CoordCube.getPruning(cod.middleSliceAndCornerPermutationPruning, index3)

        let prun = max(prun1, max(prun2, prun3))

        // too large? abort early
        if prun > state.maxDep2 {
            return prun - state.maxDep2
        }

        // try depth2 from maxDep2 down to prun
        var depth2 = state.maxDep2

        while depth2 >= prun {
            let ret = phase2(
                state, options, p2edge, p2esym, p2corn, p2csym, p2mid, depth2, state.depth1, 10, )

            if ret < 0 {
                break
            }

            defer {
                depth2 -= 1
            }

            depth2 -= ret

            state.solLen = 0
            let solution = Solution(
                inverse: options.contains(.generateInverseSolution), urfIdx: state.urfIdx,
                depth1: state.depth1, )
            for i in 0..<state.depth1 + depth2 {
                solution.appendMove(index: state.move[i])
            }
            if state.preMoveLen > 0 {
                for i in stride(from: state.preMoveLen - 1, through: 0, by: -1) {
                    solution.appendMove(index: state.preMoves[i])
                }
            }
            state.solution = solution
            state.solLen = solution.length
        }

        // if at least one solution was found
        if depth2 != state.maxDep2 {
            state.maxDep2 = min(Constants.maxPhase2Depth, state.solLen - state.length1 - 1)
            return state.probe >= state.probeMin ? 0 : 1
        }

        return 1
    }
    // swiftlint: enable function_body_length function_parameter_count

    // -1: no solution found
    // X: solution with X moves shorter than expectation. Hence, the length of the solution is depth - X
    // swiftlint: disable function_body_length function_parameter_count
    func phase2(
        _ state: SolverState,
        _ options: SolverOptions,
        _ edge: Int, _ esym: Int, _ corn: Int, _ csym: Int, _ mid: Int, _ maxl: Int, _ depth: Int,
        _ lm: Int,
    ) -> Int {
        let cod = CoordCubeData.shared
        let cud = CubieCubeData.shared
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        // goal state
        if edge == 0 && corn == 0 && mid == 0 {
            return maxl
        }

        let moveMask = MovePruning.udMovementProhibitions[lm]

        var m = 0
        while m < 10 {
            // if this m is skipped by moveMask: in Java they do `m += delta; continue;`
            // inside a for-loop which also does m++ => total increment is delta + 1
            if ((moveMask >> m) & 1) != 0 {
                let delta = (0x42 >> m) & 3
                m += delta + 1
                continue
            }

            // compute new coordinates after move m
            let midx = Int(cod.middleSlicePermutationAfterMove[mid, m])
            var cornx = Int(
                cod.cornerPermutationAfterMove[
                    corn,
                    symmetryTransformationTables.udSymmetryMovementTransformation[csym][m], ])
            let csymx = CubieCube[multiplyLeftSymmetry: (cornx & 0xF), withRightSymmetry: csym]
            cornx >>= 4

            var edgex = Int(
                cod.edgePermutationAfterMove[
                    edge,
                    symmetryTransformationTables.udSymmetryMovementTransformation[esym][m], ])
            let esymx = CubieCube[multiplyLeftSymmetry: (edgex & 0xF), withRightSymmetry: esym]
            edgex >>= 4

            let edgei = CubieCube.getInversePermutationSymmetry(
                index: edgex, symmetry: esymx, isCorner: false, )
            let corni = CubieCube.getInversePermutationSymmetry(
                index: cornx, symmetry: csymx, isCorner: true, )

            // pruning check 1
            let idxa = CubieCube[perm2CombP: corni >> 4] & 0xFF
            let idxb = Int(cud.symmetryInverseComposition[edgei & 0xf][corni & 0xf])
            let index =
                (edgei >> 4) * Constants.numberOfCombinationIndexes
                + Int(cod.cornerCombinationWithParitySymmetryConjugate[idxa, idxb])
            var prun = CoordCube.getPruning(
                cod.edgePermutationAndCornerCombinationPruning, index, )

            if prun > maxl + 1 {
                return maxl - prun + 1
            } else if prun >= maxl {
                // delta = (0x42 >> m) & 3 & (maxl - prun)
                let delta = ((0x42 >> m) & 3) & (maxl - prun)
                m += delta + 1
                continue
            }

            // pruning check 2 (max of two)
            let index1 =
                cornx * RawIndexMappings.numberOfMiddleSlicePermutationIndexes
                + Int(cod.middleSlicePermutationSymmetryConjugate[midx, csymx])
            let prun1 = CoordCube.getPruning(cod.middleSliceAndCornerPermutationPruning, index1)
            let idx2a = CubieCube[perm2CombP: cornx] & 0xFF
            let idx2b = Int(cud.symmetryInverseComposition[esymx][csymx])
            let index2 =
                edgex * Constants.numberOfCombinationIndexes
                + Int(cod.cornerCombinationWithParitySymmetryConjugate[idx2a, idx2b])
            let prun2 = CoordCube.getPruning(
                cod.edgePermutationAndCornerCombinationPruning, index2, )
            prun = max(prun1, prun2)

            if prun >= maxl {
                let delta = ((0x42 >> m) & 3) & (maxl - prun)
                m += delta + 1
                continue
            }

            // recursive step
            let ret = phase2(state, options, edgex, esymx, cornx, csymx, midx, maxl - 1, depth + 1, m)
            if ret >= 0 {
                state.move[depth] = MovePruning[mapToStandardFromUDMoveIndex: m].index
                return ret
            }
            if ret < -2 {
                break
            }
            if ret < -1 {
                // delta = (0x42 >> m) & 3
                let delta = (0x42 >> m) & 3
                m += delta + 1
                continue
            }

            m += 1
        }

        return -1
    }
    // swiftlint: enable function_body_length function_parameter_count
}
