# ``SwiftCube333TwoPhaseKit``

An efficient Swift implementation of Herbert Kociemba's two-phase algorithm for solving the Rubik's Cube.

## Overview

Cube333TwoPhase solves any solvable scramble of the 3×3×3 Rubik's Cube and is suitable for integration into iOS, macOS, tvOS, and watchOS projects.

All coordinate and pruning tables are generated lazily on first use; the package ships no binary data files. The generated tables occupy about 2.2 MB of memory (measured on macOS, Release build).

Licensed under the **MIT License**.

## Usage

```swift
let solver = Solver()
let result = try! solver.search(
    faceletString: "DUUBULDBFRBFRRULLLBRDFFFBLURDBFDFDRFRULBLUFDURRBLBDUDL",
    maxDepth: 21,
    probeMax: 100_000_000,
    probeMin: 0,
    options: []
)

switch result {
case .success(let solution, _):
    print(solution)
case .noSolution(let reason):
    print("No solution found: \(reason)")
}
```

`search` throws a `SolverError` if the facelet string is malformed or describes an unsolvable cube state. `Random.faceletString()` returns a random, solvable cube state as a facelet string.

The facelet string is a 54-character string, where any character represents one sticker on the Rubik's Cube. The characters U, R, F, D, L, and B correspond to the Upper, Right, Front, Down, Left, and Back faces of the cube, respectively. A standard color scheme is used to map each face to a color: the Upper face is white, the Right face is red, the Front face is green, the Down face is yellow, the Left face is orange, and the Back face is blue.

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

## Topics

### Articles

- <doc:HowTheTwoPhaseSearchWorks>

### Solver

- ``Solver``
- ``SolverOptions``

### Search Results and Errors

- ``SolverSearchResult``
- ``SolverError``

### Utilities

- ``Random``