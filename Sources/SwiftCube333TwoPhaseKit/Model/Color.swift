// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum Color: UInt8, CaseIterable, Sendable {
    case U = 0
    case R
    case F
    case D
    case L
    case B

    var index: Int {
        Int(rawValue)
    }

    init?(index: Int) {
        guard index >= 0 && index < 6 else {
            return nil
        }
        self.init(rawValue: UInt8(index))
    }
}

internal extension Array where Element == Color {
    subscript(facelet: Facelet) -> Color {
        get {
            return self[facelet.index]
        }
        set {
            self[facelet.index] = newValue
        }
    }
}
