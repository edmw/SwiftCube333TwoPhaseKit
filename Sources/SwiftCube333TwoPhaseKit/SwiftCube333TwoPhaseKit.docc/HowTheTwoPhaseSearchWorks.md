# How the Two-Phase Search Works

How the solver in this package finds solutions: the two-phase idea, the cube coordinates it searches in, and the pruning and symmetry techniques that keep the search fast.

## Overview

A scrambled 3×3×3 Rubik's Cube has 43 252 003 274 489 856 000 reachable states. Exploring that space move by move is infeasible; Herbert Kociemba's two-phase algorithm makes the problem tractable by splitting it into two stages that are searched separately.

- **Phase 1** orients all edges, orients all corners, and brings the four slice edges into the slice.
- **Phase 2** permutes the remaining pieces — the corners, the slice edges, and the eight U/D-layer edges — using only moves that cannot disturb the phase-1 solution.

A solution is the concatenation of the phase-1 moves and the phase-2 moves (plus optional pre-moves). Both phases are searched with iterative deepening and admissible pruning tables, so the first solution found is usually close to optimal. With ``SolverOptions/guaranteeOptimalSolution`` the search is guaranteed to return a shortest solution for the requested depth.

## Cube Coordinates

The search never looks at the 54 stickers directly. It works with six coordinate groups that together describe any reachable cube state:

| Coordinate | Describes | Number of values |
| --- | --- | --- |
| `twist` | Corner orientation | 3⁷ = 2 187 |
| `flip` | Edge orientation | 2¹¹ = 2 048 |
| `udslice` | Positions of the four slice edges | C(12, 4) = 495 |
| `edge4` | Permutation of the four slice edges | 4! = 24 |
| `edge8` | Permutation of the eight U/D edges | 8! = 40 320 |
| `corner` | Corner permutation | 8! = 40 320 |

The slice edges are the four edges between the U and D faces (FR, FL, BR, BL). Note that 495 × 24 × 40 320 = 12!, the number of all edge permutations; the corner permutation contributes a further 8!. Parity constraints couple the groups, so only half of all combinations are reachable.

## Phase 1: Orientations and Slice Positions

Phase 1 searches for a sequence of moves that reaches the state where `twist`, `flip`, and `udslice` are all solved. It may use **all 18 moves** (six faces × three turn strengths: 90° clockwise, 180°, 90° counter-clockwise).

- **Iterative deepening.** The search explores phase-1 paths of increasing length. It also enumerates *pre-moves* — short move sequences applied to the cube before phase 1 runs, letting the search approach the phase-1 subgroup from different starting offsets. Although the code permits up to 20 pre-moves, the search explores only as many as fit within the current solution length while leaving room for phase 1, so typically just a few are tried; in the returned solution they appear at the end, after the phase-2 moves. This technique often yields shorter overall solutions.
- **Pruning tables.** Three pruning tables store, for pairs of coordinates (`udslice`+`twist`, `udslice`+`flip`, `twist`+`flip`), the minimum number of moves needed to reach the phase-1 goal. They act as admissible lower bounds: a move is only explored if the bound after the move still fits within the remaining depth. A *conjugate* pruning table adds further bounds.
- **Symmetry reduction.** The 16 cube symmetries are used in two distinct ways. In the pruning tables, symmetry-equivalent states are mapped to a single canonical representative, which saves memory. During the search, a mask tracks the symmetries under which the current position is invariant; when the position is symmetric, moves that lead to positions already covered by a symmetry are redundant and skipped, which reduces the branching factor.

## Phase 2: The Remaining Permutations

Phase 2 starts from the phase-1 endpoint and searches for a sequence that solves the three remaining permutations: `corner`, `edge4`, and `edge8`.

- **Reduced move set.** Phase 2 uses only **10 moves**: U, U2, U', D, D2, D', R2, L2, F2, B2. These are exactly the moves that preserve everything phase 1 solved: U/D turns move U/D-layer edges and corners without flipping or twisting them and leave the slice edges untouched, while 180° side turns preserve edge and corner orientation and keep the slice edges inside the slice.
- **Bounded depth.** Phase-2 solutions are short; the search depth is heuristically capped at 12 moves — a search-strategy limit, not a mathematical bound.
- **Pruning tables.** `edge8` is pruned against the corner combination and parity — a 140-value index, not the full 40 320-value corner permutation — while `edge4` is pruned against the full corner permutation.
- **Endpoint transformation.** Before phase 2 starts, the search tries transforming the phase-1 endpoint by replacing the last phase-1 move (and/or the last pre-move) with its inverse on the same axis. This shifts the endpoint by a 180° turn, which lies in the phase-1 subgroup, so the endpoint stays valid while the phase-2 start state changes. A different endpoint of the same phase-1 path can admit a shorter phase-2 completion.

## Search Strategy

``Solver/search(faceletString:maxDepth:probeMax:probeMin:options:)`` ties the pieces together:

- The outer loop performs iterative deepening over the total solution length and tries the **6 URF orientations** — the cube can be rotated into six equivalent frames; orientations that are equivalent by symmetry are skipped.
- `probeMax` bounds the number of search probes before the first solution is accepted; `probeMin` keeps the search going after a first solution exists, so that a shorter one can still replace it.
- The result is a ``SolverSearchResult``: `.success` carries the solution string (optionally with the search duration, see ``SolverOptions/measureSearchDuration``), `.noSolution` reports why the search stopped.
- With ``SolverOptions/generateInverseSolution``, the inverse of the found solution is returned instead.

## Optimal Mode

By default the solver is *not* optimal: solutions are usually around 19–21 moves but can exceed God's number of 20. The superflip, for example, is optimal at 20 moves but is solved with 21 moves by the default search. With ``SolverOptions/guaranteeOptimalSolution`` the search switches to a variant that evaluates three pruning axes (UD, RL, FB — mapped through the URF orientation) to obtain admissible phase-1 bounds from every direction. It is slower, but guarantees a shortest solution within the requested `maxDepth`.

## Why the Search Is Fast

- **Admissible pruning** turns the search into a guided walk towards the goal instead of a blind exploration.
- **Symmetry reduction** and the **reduced phase-2 move set** cut the branching factor dramatically.
- **Iterative deepening** finds short solutions first and lets the probe limits bound the work.

All coordinate and pruning tables are generated lazily on first use and occupy about 2.2 MB of memory.
