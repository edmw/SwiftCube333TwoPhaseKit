// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

final internal class Solution {
    let urfIndex: Int
    let depth1: Int

    var length: Int = 0
    var moves: [Int] = Array(repeating: 0, count: 31)

    init(inverse: Bool = false, urfIdx: Int = 0, depth1: Int = 0) {
        self.urfIndex = inverse ? (urfIdx + 3) % 6 : urfIdx
        self.depth1 = depth1
    }

    func appendMove(index curMove: Int) {
        if length == 0 {
            moves[length] = curMove
            length += 1
            return
        }

        let axisCur = curMove / 3
        let axisLast = moves[length - 1] / 3

        if axisCur == axisLast {
            let pow = (curMove % 3 + moves[length - 1] % 3 + 1) % 4
            if pow == 3 {
                length -= 1
            } else {
                moves[length - 1] = axisCur * 3 + pow
            }
            return
        }

        if length > 1, axisCur % 3 == axisLast % 3, axisCur == moves[length - 2] / 3 {
            let pow = (curMove % 3 + moves[length - 2] % 3 + 1) % 4
            if pow == 3 {
                moves[length - 2] = moves[length - 1]
                length -= 1
            } else {
                moves[length - 2] = axisCur * 3 + pow
            }
            return
        }

        moves[length] = curMove
        length += 1
    }

    func getMoves() -> [Move] {
        var moves: [Move] = []

        if urfIndex < 3 {
            for i in 0..<self.length {
                moves.append(MovePruning[mapURFWithOrientation: urfIndex, andMoveIndex: self.moves[i]])
            }
        } else {
            for i in stride(from: length - 1, through: 0, by: -1) {
                moves.append(MovePruning[mapURFWithOrientation: urfIndex, andMoveIndex: self.moves[i]])
            }
        }

        return moves
    }
}
