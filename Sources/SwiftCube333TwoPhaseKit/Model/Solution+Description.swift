// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

extension Solution: CustomStringConvertible {
    func toString(separatePhases: Bool = false, appendLength: Bool = false) -> String {
        let moves = getMoves()

        var elements = moves.map { String(describing: $0) }
        if separatePhases {
            if urfIndex < 3 {
                elements.insert(".", at: depth1)
            } else {
                elements.insert(".", at: length - depth1)
            }
        }
        if appendLength {
            elements.append("(\(length)f)")
        }
        return elements.joined(separator: " ")
    }

    var description: String {
        toString()
    }
}
