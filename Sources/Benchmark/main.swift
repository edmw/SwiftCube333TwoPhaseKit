//
//  main.swift
//  SwiftCube333TwoPhaseKit
//
//  Created by Michael Baumgärtner on 22.11.25.
//

import Foundation
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif
import SwiftCube333TwoPhaseKit

#if canImport(Darwin)
func reportMemory() -> UInt64 {
    var info = mach_task_basic_info()
    var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size) / 4

    let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
        $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
            task_info(
                mach_task_self_,
                task_flavor_t(MACH_TASK_BASIC_INFO),
                $0,
                &count, )
        }
    }

    return kerr == KERN_SUCCESS ? info.resident_size : 0
}
#else
/// Resident set size in bytes, read from the Linux proc filesystem.
func reportMemory() -> UInt64 {
    guard let statm = try? String(contentsOfFile: "/proc/self/statm", encoding: .utf8) else {
        return 0
    }
    let fields = statm.split(separator: " ")
    guard fields.count >= 2, let residentPages = UInt64(fields[1]) else {
        return 0
    }
    return residentPages * UInt64(sysconf(Int32(_SC_PAGESIZE)))
}
#endif

/// Converts a `Duration` to its value in seconds.
func seconds(_ duration: Duration) -> Double {
    Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
}

/// Formats a number of seconds with millisecond precision.
func formatSeconds(_ value: Double) -> String {
    String(format: "%.3f s", value)
}

/// Prints a label and a value, padding the label so the values line up.
func reportLine(_ label: String, _ value: String) {
    let padding = String(repeating: " ", count: max(0, 56 - label.count))
    print(label + padding + value)
}

let facelets = "FUFRULLRRFFUBRULLRBDUDFUURDBFFDDBLDDRBULLFBBRLFDRBUBLD"
let warmRuns = 5
let options: SolverOptions = [.measureSearchDuration, .outputAppendLength]
let solver = Solver()
let clock = ContinuousClock()

let memoryBefore = reportMemory()

// Cold: the first search triggers the lazy generation of all tables.
let coldStart = clock.now
let coldResult = try! solver.search(
    faceletString: facelets,
    maxDepth: 21,
    probeMax: 100_000_000,
    probeMin: 10_000,
    options: options
)
let coldElapsed = clock.now - coldStart

guard case .success = coldResult else {
    print("Benchmark scramble unexpectedly has no solution.")
    exit(1)
}

// Warm: the tables are already generated, so these runs measure steady state.
var warmElapsed: [Duration] = []
var solution = ""
var pureSearch: Duration?
for _ in 0..<warmRuns {
    let start = clock.now
    let result = try! solver.search(
        faceletString: facelets,
        maxDepth: 21,
        probeMax: 100_000_000,
        probeMin: 10_000,
        options: options
    )
    warmElapsed.append(clock.now - start)
    if case let .success(solutionString, duration) = result {
        solution = solutionString
        pureSearch = duration
    }
}

let memoryAfter = reportMemory()

let coldSeconds = seconds(coldElapsed)
let warmAverage = warmElapsed.map(seconds).reduce(0, +) / Double(warmRuns)
let generation = coldSeconds - warmAverage
let memoryDeltaKB = (memoryAfter - memoryBefore) / 1024

print("SwiftCube333TwoPhaseKit — performance benchmark")
print("Scramble: \(facelets)")
print("Solution: \(solution)")
print("")
reportLine("Time to first solution (cold, incl. table generation):", formatSeconds(coldSeconds))
reportLine("Steady-state search (warm, avg of \(warmRuns)):", formatSeconds(warmAverage))
reportLine("Table generation (cold - warm):", formatSeconds(generation))
if let pureSearch {
    reportLine("Pure search time (measureSearchDuration):", formatSeconds(seconds(pureSearch)))
}
print("")
print("Memory: RSS delta \(memoryDeltaKB) KB (tables + solver)")