# SwiftCube333TwoPhaseKit

An efficient Swift implementation of Herbert Kociemba's two-phase algorithm for solving the Rubik's Cube.

This module is a Swift port of [min2phase](https://github.com/cs0x7f/min2phase/) by Chen Shuang (MIT License). 

## Description

Cube333TwoPhase implements the two-phase algorithm in Swift and is based on the original Java implementation. The algorithm solves any solvable scramble of the 3×3×3 Rubik's Cube and is suitable for integration into iOS, macOS, tvOS, and watchOS projects.

- **Minimal public API.** Five public symbols: `Solver`, `SolverOptions`, `SolverSearchResult`, `SolverError`, and `Random`. Everything else is internal.
- **No bundled data files.** All coordinate and pruning tables are generated lazily on first use and occupy about 2.2 MB of memory (measured on macOS, Release build). There is no large binary resource to ship with your app.
- **Well tested.** Every generated table is verified against a CRC32 checksum, and end-to-end tests cover known scrambles.
- **Explicit search control.** Solution depth, probe limits, and output behavior are parameters of `search`, and the search is deterministic for a given input.

Licensed under the [MIT License](LICENSE.md).

## Discussion

### Usage

```swift
import SwiftCube333TwoPhaseKit

let solver = Solver()
let result = try! solver.search(
    faceletString: "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL"
)
// All parameters after faceletString are defaulted (same defaults as
// SwiftCube444ThreePhaseKit: maxDepth 21, probeMax 1_000_000, probeMin 500,
// options []) — override only what you need:
// try! solver.search(faceletString: state, options: [.guaranteeOptimalSolution])

switch result {
case .success(let solution, _):
    print(solution)
    // Prints: "R2 U2 B2 L2 F2 U' L2 R2 B2 R2 D B2 F L' F U2 F' R' D' L2 R'"
case .noSolution(let reason):
    print("No solution found: \(reason)")
}
```

`search` throws a `SolverError` if the facelet string is malformed or describes an unsolvable cube state.

#### Parameters

- **faceletString**: The cube state as a 54-character string (see [The Facelet String](#the-facelet-string)).
- **maxDepth** (default 21): The maximum solution length in face turns. The search only accepts solutions up to this length.
- **probeMax** (default 1 000 000): An upper bound for the number of search probes, acting as a safeguard against very long searches.
- **probeMin** (default 500): The minimum number of probes the search performs before accepting a first solution. Larger values trade search time for shorter solutions.
- **options** (default `[]`): A `SolverOptions` set that controls the search strategy and the output format:
  - `.guaranteeOptimalSolution`: Search for a provably optimal solution; can increase search time.
  - `.generateInverseSolution`: Return the inverse of the found solution instead of the forward sequence.
  - `.measureSearchDuration`: Measure the search time and report it in the result.
  - `.outputAppendLength`: Append the total move count to the textual solution (for example `(19f)`).
  - `.outputSeparatePhases`: Output phase 1 and phase 2 moves as two separate sequences.

### The Facelet String

The facelet string is a 54-character string, where any character represents one sticker on the Rubik's Cube. The characters U, R, F, D, L, and B correspond to the Upper, Right, Front, Down, Left, and Back faces of the cube, respectively. A standard color scheme is used to map each face to a color: the Upper face is white, the Right face is red, the Front face is green, the Down face is yellow, the Left face is orange, and the Back face is blue. This means that a character in the string not only identifies a position on the cube but also implicitly encodes the color of that sticker according to this face orientation.

Each character corresponds to one of the 54 stickers on the cube in the following order:

```
               +----+----+----+
               |  0 |  1 |  2 |
               +----+----+----+
               |  3 |  4 |  5 |
               +----+----+----+
               |  6 |  7 |  8 |
+----+----+----+----+----+----+----+----+----+----+----+----+           +---+
| 36 | 37 | 38 | 18 | 19 | 20 |  9 | 10 | 11 | 45 | 46 | 47 |           | U |
+----+----+----+----+----+----+----+----+----+----+----+----+       +---+---+---+---+
| 39 | 40 | 41 | 21 | 22 | 23 | 12 | 13 | 14 | 48 | 49 | 50 |       | L | F | R | B |
+----+----+----+----+----+----+----+----+----+----+----+----+       +---+---+---+---+
| 42 | 43 | 44 | 24 | 25 | 26 | 15 | 16 | 17 | 51 | 52 | 53 |           | D |
+----+----+----+----+----+----+----+----+----+----+----+----+           +---+
               | 27 | 28 | 29 |
               +----+----+----+
               | 30 | 31 | 32 |
               +----+----+----+
               | 33 | 34 | 35 |
               +----+----+----+
```

For example, a completely solved cube is represented by the string `"UUUUUUUUURRRRRRRRRFFFFFFFFFDDDDDDDDDLLLLLLLLLBBBBBBBBB"`.

The solution is expressed using standard Singmaster notation, where each letter represents a quarter-turn of one face of the cube. The basic moves are **U**, **R**, **F**, **D**, **L**, and **B**, referring to the Up, Right, Front, Down, Left, and Back faces. A letter on its own denotes a 90-degree clockwise turn of that face. A letter followed by an apostrophe (for example R') denotes a 90-degree counter-clockwise turn. A letter followed by the number 2 (such as U2) indicates a 180-degree turn. Moves are applied in the order they appear in the string, from left to right.

### How the Two-Phase Search Works

How the solver in this package finds solutions: the two-phase idea, the cube coordinates it searches in, and the pruning and symmetry techniques that keep the search fast.

#### Overview

A scrambled 3×3×3 Rubik's Cube has 43 252 003 274 489 856 000 reachable states. Exploring that space move by move is infeasible; Herbert Kociemba's two-phase algorithm makes the problem tractable by splitting it into two stages that are searched separately.

- **Phase 1** orients all edges, orients all corners, and brings the four slice edges into the slice.
- **Phase 2** permutes the remaining pieces — the corners, the slice edges, and the eight U/D-layer edges — using only moves that cannot disturb the phase-1 solution.

A solution is the concatenation of the phase-1 moves and the phase-2 moves (plus optional pre-moves). Both phases are searched with iterative deepening and admissible pruning tables, so the first solution found is usually close to optimal. With ``SolverOptions/guaranteeOptimalSolution`` the search is guaranteed to return a shortest solution for the requested depth.

#### Cube Coordinates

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

#### Phase 1: Orientations and Slice Positions

Phase 1 searches for a sequence of moves that reaches the state where `twist`, `flip`, and `udslice` are all solved. It may use **all 18 moves** (six faces × three turn strengths: 90° clockwise, 180°, 90° counter-clockwise).

- **Iterative deepening.** The search explores phase-1 paths of increasing length. It also enumerates *pre-moves* — short move sequences applied to the cube before phase 1 runs, letting the search approach the phase-1 subgroup from different starting offsets. Although the code permits up to 20 pre-moves, the search explores only as many as fit within the current solution length while leaving room for phase 1, so typically just a few are tried; in the returned solution they appear at the end, after the phase-2 moves. This technique often yields shorter overall solutions.
- **Pruning tables.** Three pruning tables store, for pairs of coordinates (`udslice`+`twist`, `udslice`+`flip`, `twist`+`flip`), the minimum number of moves needed to reach the phase-1 goal. They act as admissible lower bounds: a move is only explored if the bound after the move still fits within the remaining depth. A *conjugate* pruning table adds further bounds.
- **Symmetry reduction.** The 16 cube symmetries are used in two distinct ways. In the pruning tables, symmetry-equivalent states are mapped to a single canonical representative, which saves memory. During the search, a mask tracks the symmetries under which the current position is invariant; when the position is symmetric, moves that lead to positions already covered by a symmetry are redundant and skipped, which reduces the branching factor.

#### Phase 2: The Remaining Permutations

Phase 2 starts from the phase-1 endpoint and searches for a sequence that solves the three remaining permutations: `corner`, `edge4`, and `edge8`.

- **Reduced move set.** Phase 2 uses only **10 moves**: U, U2, U', D, D2, D', R2, L2, F2, B2. These are exactly the moves that preserve everything phase 1 solved: U/D turns move U/D-layer edges and corners without flipping or twisting them and leave the slice edges untouched, while 180° side turns preserve edge and corner orientation and keep the slice edges inside the slice.
- **Bounded depth.** Phase-2 solutions are short; the search depth is heuristically capped at 12 moves — a search-strategy limit, not a mathematical bound.
- **Pruning tables.** `edge8` is pruned against the corner combination and parity — a 140-value index, not the full 40 320-value corner permutation — while `edge4` is pruned against the full corner permutation.
- **Endpoint transformation.** Before phase 2 starts, the search tries transforming the phase-1 endpoint by replacing the last phase-1 move (and/or the last pre-move) with its inverse on the same axis. This shifts the endpoint by a 180° turn, which lies in the phase-1 subgroup, so the endpoint stays valid while the phase-2 start state changes. A different endpoint of the same phase-1 path can admit a shorter phase-2 completion.

#### Search Strategy

``Solver/search(faceletString:maxDepth:probeMax:probeMin:options:)`` ties the pieces together:

- The outer loop performs iterative deepening over the total solution length and tries the **6 URF orientations** — the cube can be rotated into six equivalent frames; orientations that are equivalent by symmetry are skipped.
- `probeMax` bounds the number of search probes before the first solution is accepted; `probeMin` keeps the search going after a first solution exists, so that a shorter one can still replace it.
- The result is a ``SolverSearchResult``: `.success` carries the solution string (optionally with the search duration, see ``SolverOptions/measureSearchDuration``), `.noSolution` reports why the search stopped.
- With ``SolverOptions/generateInverseSolution``, the inverse of the found solution is returned instead.

#### Optimal Mode

By default the solver is *not* optimal: solutions are usually around 19–21 moves but can exceed God's number of 20. The superflip, for example, is optimal at 20 moves but is solved with 21 moves by the default search. With ``SolverOptions/guaranteeOptimalSolution`` the search switches to a variant that evaluates three pruning axes (UD, RL, FB — mapped through the URF orientation) to obtain admissible phase-1 bounds from every direction. It is slower, but guarantees a shortest solution within the requested `maxDepth`.

#### Why the Search Is Fast

- **Admissible pruning** turns the search into a guided walk towards the goal instead of a blind exploration.
- **Symmetry reduction** and the **reduced phase-2 move set** cut the branching factor dramatically.
- **Iterative deepening** finds short solutions first and lets the probe limits bound the work.

All coordinate and pruning tables are generated lazily on first use.

### Generating Scrambles

`Random.faceletString()` returns a random, solvable cube state as a facelet string — useful for scrambles and test input:

```swift
let scramble = Random.faceletString()
```

## Requirements

- Swift 6.2 toolchain (Xcode 26 or later)
- macOS 13+, iOS 16+, tvOS 16+, watchOS 10+

## Installation

### Swift Package Manager

Add the package to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://codeberg.org/edmw/SwiftCube333TwoPhaseKit.git", from: "1.0.0"),
]
```

Then add `"SwiftCube333TwoPhaseKit"` to the dependencies of your target. In Xcode, use *File → Add Package Dependencies…* and enter the repository URL.

## Performance

Measured on an Apple M1 Max (MacBook Pro) with a Release build (`swift run -c release Benchmark`), solving a 19-move scramble with `maxDepth: 21`, `probeMax: 100_000_000`, and `probeMin: 10_000`:

- The first `search` call generates all coordinate and pruning tables lazily. The time to the first solution is about 0.41 seconds, of which about 0.12 seconds is this one-time table generation.
- Once the tables are generated, a solve takes about 0.29 seconds (steady state).
- All coordinate and pruning tables together occupy about 2.2 MB of memory.
- The tables are generated once, lazily, on first use; there is no separate data file to load or bundle.

`probeMin` strongly influences both the runtime and the solution length: it is the minimum number of probes performed before an early solution is accepted, so a lower value returns the first usable solution sooner, while a higher value spends more probes looking for a shorter one. Measured in a Release build on an iPhone 16 Pro, with the tables pre-generated via ``Solver/installTables()``, solving the Benchmark scramble above with `maxDepth: 21` and `probeMax: 100_000_000` took:

| `probeMin` | Moves | Time |
| ---: | ---: | ---: |
| 100 | 21 | 3.44 ms |
| 10,000 | 19 | 217.99 ms |

Here the lower `probeMin` answered in about 1/63 of the time but with a longer solution (21 instead of 19 moves). The `10,000` row uses the same scramble and parameters as the Apple M1 Max measurement above, so the two are comparable apart from the device (the M1 Max figure is the average of five warm runs; the iPhone figure is a single warm run).

## Thread Safety

The solver is safe to use from multiple threads:

- `Solver` is a stateless class. Every `search` call works only on local state, so you can call it concurrently from any number of threads, even on the same `Solver` instance.
- All coordinate and pruning tables are generated lazily on first use. The Swift runtime guarantees that this generation happens exactly once, even if multiple threads access the tables for the first time at the same moment.
- After generation, all tables are immutable. This is enforced by the type system: the table storage is `let`, and the read API has no mutating counterparts. Concurrent reads are therefore safe.
- `Solver`, `SolverSearchResult`, and `SolverError` conform to `Sendable` and can be passed across concurrency domains.

The first `search` call triggers the table generation, which takes a noticeable amount of time. To avoid this latency during the first solve, call ``Solver/installTables()`` on a background thread at app start; it pre-generates the tables, so the first `search` runs at steady-state speed.

## Versioning

This package follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html). Versions are expressed as Git tags (`1.0.0`, without a `v` prefix), and every release is documented in the [CHANGELOG](CHANGELOG.md).

- A **major** version bump (for example `2.0.0`) indicates breaking changes to the public API — including adding cases to the public enums `SolverSearchResult`, `SolverSearchResult.NoSolutionReason`, or `SolverError`, because exhaustive `switch` statements in consumer code would no longer compile.
- A **minor** version bump (for example `1.1.0`) adds functionality in a backward-compatible manner.
- A **patch** version bump (for example `1.0.1`) contains bug fixes and documentation changes without API changes.

Consumers typically depend on a version range such as `from: "1.0.0"`, which accepts all compatible versions below the next major version.
