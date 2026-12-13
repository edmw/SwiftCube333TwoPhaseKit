// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum Phase1PreResult {
    case foundOrLimitReached
    case notFound
}

internal enum Phase1Result {
    case foundOrLimitReached
    case nextPower
    case nextAxis

    static func fromPhase2PreResult(_ result: Phase2PreResult) -> Self {
        switch result {
        case .foundOrLimitReached: .foundOrLimitReached
        case .nextPower: .nextPower
        case .nextAxis: .nextAxis
        }
    }
}

internal extension Solver {
    // swiftlint: disable function_body_length function_parameter_count
    func phase1PreMoves(
        maxl: Int,
        lm: Int,
        cubieCube: CubieCube,
        ssym: UInt64,
        _ state: SolverState,
        _ options: SolverOptions,
    ) -> Phase1PreResult {
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        state.preMoveLen = state.maxPreMoves - maxl

        if state.isRec
            ? state.depth1 == state.length1 - state.preMoveLen
            : (state.preMoveLen == 0 || ((0x36FB7 >> lm) & 1) == 0)
        {
            state.depth1 = state.length1 - state.preMoveLen
            state.phase1Cubie[0] = cubieCube
            state.allowShorter = state.depth1 == Constants.minPhase1PreLength && state.preMoveLen != 0

            if state.nodeUD[state.depth1 + 1].setWithPrun(with: cubieCube, depth: state.depth1)
                && phase1(
                    node: state.nodeUD[state.depth1 + 1], ssym: ssym, maxl: state.depth1, lm: -1, state,
                    options) == .foundOrLimitReached
            {
                return .foundOrLimitReached
            }
        }

        if maxl == 0 || state.preMoveLen + Constants.minPhase1PreLength >= state.length1 {
            return .notFound
        }

        var skipMoves = CubieCube.getSkipMoves(ssym)

        if maxl == 1 || state.preMoveLen + 1 + Constants.minPhase1PreLength >= state.length1 {
            skipMoves |= 0x36FB7
        }

        let lmAdj = lm / 3 * 3

        for var m in 0..<18 {
            if m == lmAdj || m == lmAdj - 9 || m == lmAdj + 9 {
                m += 2
                continue
            }

            if (state.isRec && m != state.preMoves[state.maxPreMoves - maxl])
                || ((skipMoves & (1 << m)) != 0)
            {
                continue
            }

            Math.cornerMultiply(CubieCube[cubeMovement: m], cubieCube, into: state.preMoveCubes[maxl])
            Math.edgeMultiply(CubieCube[cubeMovement: m], cubieCube, into: state.preMoveCubes[maxl])

            state.preMoves[state.maxPreMoves - maxl] = m

            let ret = phase1PreMoves(
                maxl: maxl - 1,
                lm: m,
                cubieCube: state.preMoveCubes[maxl],
                ssym: ssym & UInt64(symmetryTransformationTables.movementSelfSymmetry[m]),
                state,
                options,
            )
            if ret == .foundOrLimitReached {
                return .foundOrLimitReached
            }
        }
        return .notFound
    }
    // swiftlint: enable function_body_length function_parameter_count

    // swiftlint: disable function_body_length function_parameter_count cyclomatic_complexity
    func phase1(
        node: CoordCube,
        ssym: UInt64,
        maxl: Int,
        lm: Int,
        _ state: SolverState,
        _ options: SolverOptions,
    ) -> Phase1Result {
        let data = CoordCubeData.shared
        let udSlicePositionAfterMove = data.udSlicePositionAfterMove
        let edgeOrientationAfterMove = data.edgeOrientationAfterMove
        let cornerOrientationAfterMove = data.cornerOrientationAfterMove
        let udSliceSymmetryConjugate = data.udSliceSymmetryConjugate
        let udSliceAndCornerOrientationPruning = data.udSliceAndCornerOrientationPruning
        let udSliceAndEdgeOrientationPruning = data.udSliceAndEdgeOrientationPruning
        let cornerOrientationAndEdgeOrientationPruning = data.cornerOrientationAndEdgeOrientationPruning
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        // goal reached?
        if node.prun == 0 && maxl < 5 {
            if state.allowShorter || maxl == 0 {
                defer { state.depth1 += maxl }
                state.depth1 -= maxl
                let ret = initPhase2Pre(state, options)
                return Phase1Result.fromPhase2PreResult(ret)
            } else {
                return .nextPower
            }
        }

        let skipMoves = CubieCube.getSkipMoves(ssym)

        // main loop over axes
        var axis = 0
        while axis < 18 {
            if axis == lm || axis == lm - 9 {
                axis += 3
                continue
            }

            // turn strength (power)
            var power = 0
            while power < 3 {
                let m = axis + power

                if (state.isRec && m != state.move[state.depth1 - maxl])
                    || (skipMoves != 0 && (skipMoves & (1 << m)) != 0)
                {
                    power += 1
                    continue
                }

                // normal pruning check
                var prun = state.nodeUD[maxl].doMovePrun(
                    from: node, move: m, isPhase1: true,
                    udSlicePositionAfterMove,
                    edgeOrientationAfterMove,
                    cornerOrientationAfterMove,
                    udSliceSymmetryConjugate,
                    udSliceAndCornerOrientationPruning,
                    udSliceAndEdgeOrientationPruning,
                    cornerOrientationAndEdgeOrientationPruning,
                )
                if prun > maxl {
                    break  // next axis
                } else if prun == maxl {
                    power += 1
                    continue  // next power
                }

                // conjugate pruning (if active)
                if Constants.useConjugatePruning {
                    prun = state.nodeUD[maxl].doMovePrunConj(
                        from: node, move: m,
                        edgeOrientationAfterMove,
                        cornerOrientationAfterMove,
                        cornerOrientationAndEdgeOrientationPruning,
                    )
                    if prun > maxl {
                        break  // next axis
                    } else if prun == maxl {
                        power += 1
                        continue  // next power
                    }
                }

                // move accepted
                state.move[state.depth1 - maxl] = m
                state.valid1 = min(state.valid1, state.depth1 - maxl)

                let nextNode = state.nodeUD[maxl]
                let nextSsym = ssym & UInt64(symmetryTransformationTables.movementSelfSymmetry[m])
                let ret = phase1(
                    node: nextNode,
                    ssym: nextSsym,
                    maxl: maxl - 1,
                    lm: axis,
                    state,
                    options,
                )
                if ret == .foundOrLimitReached {
                    return .foundOrLimitReached
                } else if ret == .nextAxis {
                    break
                }
                power += 1
            }
            axis += 3
        }
        return .nextPower
    }
    // swiftlint: enable function_body_length function_parameter_count cyclomatic_complexity

    // swiftlint: disable function_body_length function_parameter_count cyclomatic_complexity
    func phase1opt(
        _ state: SolverState,
        _ options: SolverOptions,
        _ ud: CoordCube,
        _ rl: CoordCube,
        _ fb: CoordCube,
        _ ssym: UInt64,
        _ maxl: Int,
        _ lm: Int,
    ) -> Phase1Result {
        let data = CoordCubeData.shared
        let udSlicePositionAfterMove = data.udSlicePositionAfterMove
        let edgeOrientationAfterMove = data.edgeOrientationAfterMove
        let cornerOrientationAfterMove = data.cornerOrientationAfterMove
        let udSliceSymmetryConjugate = data.udSliceSymmetryConjugate
        let udSliceAndCornerOrientationPruning = data.udSliceAndCornerOrientationPruning
        let udSliceAndEdgeOrientationPruning = data.udSliceAndEdgeOrientationPruning
        let cornerOrientationAndEdgeOrientationPruning = data.cornerOrientationAndEdgeOrientationPruning
        let symmetryTransformationTables = SymmetryTransformationTables.shared

        // phase-1 goal condition
        if ud.prun == 0 && rl.prun == 0 && fb.prun == 0 && maxl < 5 {
            state.maxDep2 = maxl
            state.depth1 = state.length1 - maxl
            return initPhase2Pre(state, options) == .foundOrLimitReached ? .foundOrLimitReached : .nextPower
        }

        let skipMoves = CubieCube.getSkipMoves(ssym)

        // outer loop over axes (0,3,6,...,15)
        for axis in stride(from: 0, to: 18, by: 3) {
            if axis == lm || axis == lm - 9 {
                continue
            }

            // inner loop over powers (0,1,2)
            for power in 0..<3 {
                var m = axis + power

                // skip on recursion / skipmask
                if (state.isRec && m != state.move[state.length1 - maxl])
                    || (skipMoves != 0 && (skipMoves & (1 << m)) != 0)
                {
                    continue
                }

                // UD axis
                let pruningUD = max(
                    state.nodeUD[maxl].doMovePrun(
                        from: ud, move: m, isPhase1: false,
                        udSlicePositionAfterMove,
                        edgeOrientationAfterMove,
                        cornerOrientationAfterMove,
                        udSliceSymmetryConjugate,
                        udSliceAndCornerOrientationPruning,
                        udSliceAndEdgeOrientationPruning,
                        cornerOrientationAndEdgeOrientationPruning,
                    ),
                    Constants.useConjugatePruning
                        ? state.nodeUD[maxl].doMovePrunConj(
                            from: ud, move: m,
                            edgeOrientationAfterMove,
                            cornerOrientationAfterMove,
                            cornerOrientationAndEdgeOrientationPruning,
                        ) : 0,
                )

                if pruningUD > maxl { break }
                if pruningUD == maxl { continue }

                // RL axis
                m = MovePruning[mapURFWithOrientation: 2, andMoveIndex: m].index

                let pruningRL = max(
                    state.nodeRL[maxl].doMovePrun(
                        from: rl, move: m, isPhase1: false,
                        udSlicePositionAfterMove,
                        edgeOrientationAfterMove,
                        cornerOrientationAfterMove,
                        udSliceSymmetryConjugate,
                        udSliceAndCornerOrientationPruning,
                        udSliceAndEdgeOrientationPruning,
                        cornerOrientationAndEdgeOrientationPruning,
                    ),
                    Constants.useConjugatePruning
                        ? state.nodeRL[maxl].doMovePrunConj(
                            from: rl, move: m,
                            edgeOrientationAfterMove,
                            cornerOrientationAfterMove,
                            cornerOrientationAndEdgeOrientationPruning,
                        ) : 0,
                )

                if pruningRL > maxl { break }
                if pruningRL == maxl { continue }

                // FB axis
                m = MovePruning[mapURFWithOrientation: 2, andMoveIndex: m].index

                var pruningFB = max(
                    state.nodeFB[maxl].doMovePrun(
                        from: fb, move: m, isPhase1: false,
                        udSlicePositionAfterMove,
                        edgeOrientationAfterMove,
                        cornerOrientationAfterMove,
                        udSliceSymmetryConjugate,
                        udSliceAndCornerOrientationPruning,
                        udSliceAndEdgeOrientationPruning,
                        cornerOrientationAndEdgeOrientationPruning,
                    ),
                    Constants.useCombinationPruning
                        ? state.nodeFB[maxl].doMovePrunConj(
                            from: fb, move: m,
                            edgeOrientationAfterMove,
                            cornerOrientationAfterMove,
                            cornerOrientationAndEdgeOrientationPruning,
                        ) : 0,
                )

                // special case: all 3 prunings equal and not 0
                if pruningUD == pruningRL && pruningRL == pruningFB && pruningFB != 0 {
                    pruningFB += 1
                }

                if pruningFB > maxl { break }
                if pruningFB == maxl { continue }

                // rotate m back (third URF switch)
                m = MovePruning[mapURFWithOrientation: 2, andMoveIndex: m].index

                // save move
                state.move[state.length1 - maxl] = m
                state.valid1 = min(state.valid1, state.length1 - maxl)

                let nextSym = ssym & UInt64(symmetryTransformationTables.movementSelfSymmetry[m])

                let ret = phase1opt(
                    state,
                    options,
                    state.nodeUD[maxl],
                    state.nodeRL[maxl],
                    state.nodeFB[maxl],
                    nextSym,
                    maxl - 1,
                    axis,
                )
                if ret == .foundOrLimitReached {
                    return .foundOrLimitReached
                }
            }
        }
        return .nextPower
    }
    // swiftlint: enable function_body_length function_parameter_count cyclomatic_complexity
}
