// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal extension CubieCube {
    static func from(_ faceletString: String) throws -> CubieCube {
        guard faceletString.count == 54 else {
            throw CubeCubieError.invalidFaceletStringLength(expected: 54, actual: faceletString.count)
        }

        let faceletColors = try CubieCube.colors(for: faceletString)
        let cubieCube = CubieCube.from(faceletColors)
        try cubieCube.verify()

        return cubieCube
    }

    static func from(_ faceletColors: [Color]) -> CubieCube {
        precondition(faceletColors.count == 54)

        let cubieCube = CubieCube()

        // Corners
        var orientation = 0
        // Find orientation by looking for the corner with U or D color
        for i in 0..<8 {
            for o in 0..<3 {
                let color1 = faceletColors[Facelet.cornerMap[i][o]]
                if color1 == .U || color1 == .D {
                    orientation = o
                    break
                }
            }
            // Get other two colors of this corner
            let color2 = faceletColors[Facelet.cornerMap[i][(orientation + 1) % 3]]
            let color3 = faceletColors[Facelet.cornerMap[i][(orientation + 2) % 3]]
            // Find which corner piece this represents
            for j in 0..<8 {
                if color2 == Facelet.cornerMap[j][1].color && color3 == Facelet.cornerMap[j][2].color {
                    cubieCube.ca[i] = Int8(((orientation % 3) << 3) | j)
                    break
                }
            }
        }
        // Edges
        for i in 0..<12 {
            for j in 0..<12 {
                // Check normal orientation
                if faceletColors[Facelet.edgeMap[i][0]] == Facelet.edgeMap[j][0].color
                    && faceletColors[Facelet.edgeMap[i][1]] == Facelet.edgeMap[j][1].color
                {
                    cubieCube.ea[i] = Int8(j << 1)
                    break
                }
                // Check flipped orientation
                if faceletColors[Facelet.edgeMap[i][0]] == Facelet.edgeMap[j][1].color
                    && faceletColors[Facelet.edgeMap[i][1]] == Facelet.edgeMap[j][0].color
                {
                    cubieCube.ea[i] = Int8((j << 1) | 1)
                    break
                }
            }
        }

        return cubieCube
    }

    static func colors(for faceletString: String) throws -> [Color] {
        precondition(faceletString.count == 54)

        var colors: [Color] = Array(repeating: .U, count: 54)

        // Centers
        let centers = Facelet.centers.map {
            faceletString[faceletString.index(faceletString.startIndex, offsetBy: $0.index)]
        }
        // Facelets
        var count = 0
        for i in 0..<54 {
            let faceletChar = faceletString[faceletString.index(faceletString.startIndex, offsetBy: i)]
            if let centerColorIndex = centers.firstIndex(of: faceletChar),
                let color = Color(index: centerColorIndex)
            {
                colors[i] = color
                count += 1 << (color.index << 2)
            } else {
                throw CubeCubieError.invalidFaceletString("invalid character at index \(i)")
            }
        }
        guard count == 0x999999 else {
            throw CubeCubieError.invalidFaceletString("invalid string")
        }
        return colors
    }

    func toFaceletString() -> String {
        let faceColors = "URFDLB"
        var facelets: [Character] = Array(repeating: " ", count: 54)

        // Initialize with face colors based on position
        for i in 0..<54 {
            facelets[i] = faceColors[faceColors.index(faceColors.startIndex, offsetBy: i / 9)]
        }

        // Process corners
        for c in 0..<8 {
            let j = Int(ca[c] & 0x7)  // corner cubie with index j is at position c
            let ori = Int(ca[c] >> 3)  // orientation of this cubie

            for n in 0..<3 {
                let faceletIndex = Facelet.cornerMap[c][(n + ori) % 3].index
                let colorIndex = Facelet.cornerMap[j][n].index / 9
                facelets[faceletIndex] =
                    faceColors[faceColors.index(faceColors.startIndex, offsetBy: colorIndex)]
            }
        }

        // Process edges
        for e in 0..<12 {
            let j = Int(ea[e] >> 1)  // edge cubie with index j is at position e
            let ori = Int(ea[e] & 1)  // orientation of this cubie

            for n in 0..<2 {
                let faceletIndex = Facelet.edgeMap[e][(n + ori) % 2].index
                let colorIndex = Facelet.edgeMap[j][n].index / 9
                facelets[faceletIndex] =
                    faceColors[faceColors.index(faceColors.startIndex, offsetBy: colorIndex)]
            }
        }

        return String(facelets)
    }
}
