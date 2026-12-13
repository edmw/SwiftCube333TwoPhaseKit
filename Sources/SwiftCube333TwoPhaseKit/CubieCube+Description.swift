// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

extension CubieCube: CustomStringConvertible {
    var description: String {
        var description: [String] = []

        // Corners
        for i in 0..<8 {
            description.append("|\(ca[i] & 7) \(ca[i] >> 3)")
        }
        description.append("|")
        // Edges
        for i in 0..<12 {
            description.append("|\(ea[i] >> 1) \(ea[i] & 1)")
        }
        description.append("|")

        return description.joined()
    }
}
