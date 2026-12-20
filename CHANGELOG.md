# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.1.0] – 2026-12-20

### Added

- `Solver.search(faceletString:maxDepth:probeMax:probeMin:options:)`: all
  parameters after `faceletString` now have default values (`maxDepth: 21`,
  `probeMax: 1_000_000`, `probeMin: 500`, `options: []` — the same defaults as
  SwiftCube444ThreePhaseKit), so the common call is `search(faceletString:)`.
  Source- and binary-compatible change (MINOR).

## [1.0.0] – 2026-12-13

First release of SwiftCube333TwoPhaseKit, a Swift port of [min2phase](https://github.com/cs0x7f/min2phase/) implementing Herbert Kociemba's two-phase algorithm for the 3×3×3 Rubik's Cube.
