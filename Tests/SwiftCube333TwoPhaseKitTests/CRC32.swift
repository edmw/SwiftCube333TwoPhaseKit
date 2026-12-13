// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

@testable import SwiftCube333TwoPhaseKit

struct CRC32 {
    static let table: [UInt32] = {
        (0..<256).map { i -> UInt32 in
            var c = UInt32(i)
            for _ in 0..<8 {
                if c & 1 == 1 {
                    c = 0xEDB88320 ^ (c >> 1)
                } else {
                    c >>= 1
                }
            }
            return c
        }
    }()

    static func compute<T: UInt8Array1D>(_ data: T) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for value in data {
            let idx = Int((crc ^ UInt32(value)) & 0xFF)
            crc = table[idx] ^ (crc >> 8)
        }
        return crc ^ 0xFFFFFFFF
    }

    static func compute<T: UInt16Array1D>(_ data: T) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for value in data {
            let high = UInt8((value >> 8) & 0xFF)
            var idx = Int((crc ^ UInt32(high)) & 0xFF)
            crc = table[idx] ^ (crc >> 8)
            let low = UInt8(value & 0xFF)
            idx = Int((crc ^ UInt32(low)) & 0xFF)
            crc = table[idx] ^ (crc >> 8)
        }
        return crc ^ 0xFFFFFFFF
    }

    static func compute64<T: IntArray1D>(_ data: T) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for value in data {
            var idx: Int
            let byte1 = UInt8((value >> 24) & 0xFF)
            idx = Int((crc ^ UInt32(byte1)) & 0xFF)
            crc = table[idx] ^ (crc >> 8)
            let byte2 = UInt8((value >> 16) & 0xFF)
            idx = Int((crc ^ UInt32(byte2)) & 0xFF)
            crc = table[idx] ^ (crc >> 8)
            let byte3 = UInt8((value >> 8) & 0xFF)
            idx = Int((crc ^ UInt32(byte3)) & 0xFF)
            crc = table[idx] ^ (crc >> 8)
            let byte4 = UInt8(value & 0xFF)
            idx = Int((crc ^ UInt32(byte4)) & 0xFF)
            crc = table[idx] ^ (crc >> 8)
        }
        return crc ^ 0xFFFFFFFF
    }

    static func compute2D<T: UInt16Array2D>(_ data: T) -> UInt32 {
        var crc: UInt32 = 0xFFFFFFFF
        for row in data {
            for value in row {
                let high = UInt8((value >> 8) & 0xFF)
                var idx = Int((crc ^ UInt32(high)) & 0xFF)
                crc = table[idx] ^ (crc >> 8)
                let low = UInt8(value & 0xFF)
                idx = Int((crc ^ UInt32(low)) & 0xFF)
                crc = table[idx] ^ (crc >> 8)
            }
        }
        return crc ^ 0xFFFFFFFF
    }
}
