// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal enum Facelet: UInt8, CaseIterable, Sendable {
    case U1 = 0, U2, U3, U4, U5, U6, U7, U8, U9
    case R1, R2, R3, R4, R5, R6, R7, R8, R9
    case F1, F2, F3, F4, F5, F6, F7, F8, F9
    case D1, D2, D3, D4, D5, D6, D7, D8, D9
    case L1, L2, L3, L4, L5, L6, L7, L8, L9
    case B1, B2, B3, B4, B5, B6, B7, B8, B9

    static let centers: [Facelet] = [.U5, .R5, .F5, .D5, .L5, .B5]

    static let cornerMap: [[Facelet]] = [
        [.U9, .R1, .F3],
        [.U7, .F1, .L3],
        [.U1, .L1, .B3],
        [.U3, .B1, .R3],
        [.D3, .F9, .R7],
        [.D1, .L9, .F7],
        [.D7, .B9, .L7],
        [.D9, .R9, .B7],
    ]

    static let edgeMap: [[Facelet]] = [
        [.U6, .R2],
        [.U8, .F2],
        [.U4, .L2],
        [.U2, .B2],
        [.D6, .R8],
        [.D2, .F8],
        [.D4, .L8],
        [.D8, .B8],
        [.F6, .R4],
        [.F4, .L6],
        [.B6, .L4],
        [.B4, .R6],
    ]

    var index: Int {
        Int(rawValue)
    }

    init?(index: Int) {
        guard index >= 0 && index < 54 else {
            return nil
        }
        self.init(rawValue: UInt8(index))
    }

    var color: Color {
        switch self {
        case .U1, .U2, .U3, .U4, .U5, .U6, .U7, .U8, .U9:
            return .U
        case .R1, .R2, .R3, .R4, .R5, .R6, .R7, .R8, .R9:
            return .R
        case .F1, .F2, .F3, .F4, .F5, .F6, .F7, .F8, .F9:
            return .F
        case .D1, .D2, .D3, .D4, .D5, .D6, .D7, .D8, .D9:
            return .D
        case .L1, .L2, .L3, .L4, .L5, .L6, .L7, .L8, .L9:
            return .L
        case .B1, .B2, .B3, .B4, .B5, .B6, .B7, .B8, .B9:
            return .B
        }
    }
}
