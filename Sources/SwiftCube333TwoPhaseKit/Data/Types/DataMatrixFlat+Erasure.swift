// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved

internal final class AnyDataMatrixFlat<Element> {
    private let _get: (Int, Int) -> Element
    private let _rows: () -> Int
    private let _cols: () -> Int

    var rows: Int { _rows() }

    var cols: Int { _cols() }

    init<Tag: DataMatrixTag>(_ matrix: DataMatrixFlat<Tag, Element>) {
        _get = { row, col in matrix[row, col] }
        _rows = { Tag.rows }
        _cols = { Tag.cols }
    }

    subscript(row: Int, col: Int) -> Element {
        _get(row, col)
    }
}
