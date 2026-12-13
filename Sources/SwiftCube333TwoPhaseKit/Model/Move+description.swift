// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

extension Move: CustomStringConvertible {
    var description: String {
        [
            "U", "U2", "U'",
            "R", "R2", "R'",
            "F", "F2", "F'",
            "D", "D2", "D'",
            "L", "L2", "L'",
            "B", "B2", "B'",
        ][self.index]
    }
}
