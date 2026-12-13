// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved

internal class DataMatrixFlat<Tag: DataMatrixTag, Element>: ExpressibleByArrayLiteral {
    let data: ContiguousArray<Element>

    init(_ value: Element) where Element: ExpressibleByIntegerLiteral {
        data = ContiguousArray(repeating: value, count: Tag.rows * Tag.cols)
    }

    init(buffer: ContiguousArray<Element>) {
        precondition(buffer.count == Tag.rows * Tag.cols, "DataMatrixFlat buffer size mismatch")
        data = buffer
    }

    required init(arrayLiteral elements: [Element]...) {
        var flat: [Element] = []
        for row in elements {
            flat.append(contentsOf: row)
        }
        data = ContiguousArray(flat)
    }

    @inline(__always)
    subscript(row: Int, col: Int) -> Element {
        data[row * Tag.cols + col]
    }

    @inline(__always)
    var rawData: ContiguousArray<Element> { data }

    var rows: Int { Tag.rows }

    var cols: Int { Tag.cols }
}
