// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal extension CubieCube {
    func invert() {
        let cubieCube = CubieCube()
        for edge in 0..<12 {
            let originalEdge = Int(ea[edge] >> 1)
            let flipStatus = ea[edge] & 1
            cubieCube.ea[originalEdge] = Int8(edge << 1 | Int(flipStatus))
        }
        for corner in 0..<8 {
            let originalCorner = Int(ca[corner] & 0x7)
            let twistValue = Int(ca[corner] >> 3)
            let inverseTwist = (0x20 >> twistValue) & 0x18
            cubieCube.ca[originalCorner] = Int8(corner | inverseTwist)
        }
        copy(from: cubieCube)
    }
}
