// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum Move: UInt8, CaseIterable, Sendable {
    case Ux1 = 0, Ux2, Ux3
    case Rx1 = 3, Rx2, Rx3
    case Fx1 = 6, Fx2, Fx3
    case Dx1 = 9, Dx2, Dx3
    case Lx1 = 12, Lx2, Lx3
    case Bx1 = 15, Bx2, Bx3

    var index: Int {
        Int(rawValue)
    }

    init?(index: Int) {
        guard index >= 0 && index < 18 else {
            return nil
        }
        self.init(rawValue: UInt8(index))
    }
}
