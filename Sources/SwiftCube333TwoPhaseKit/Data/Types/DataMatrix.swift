// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved

internal protocol DataMatrixTag {
    static var rows: Int { get }
    static var cols: Int { get }
}

internal class DataMatrix<Tag: DataMatrixTag, Element>: ExpressibleByArrayLiteral {
    let data: ContiguousArray<ContiguousArray<Element>>

    init(_ value: Element) where Element: ExpressibleByIntegerLiteral {
        data = ContiguousArray(
            repeating: ContiguousArray(repeating: value, count: Tag.cols),
            count: Tag.rows
        )
    }

    init(buffer: ContiguousArray<ContiguousArray<Element>>) {
        precondition(buffer.count == Tag.rows, "DataMatrix buffer row count mismatch")
        data = buffer
    }

    required init(arrayLiteral elements: [Element]...) {
        let rows: ContiguousArray<ContiguousArray<Element>> = ContiguousArray(
            elements.map { ContiguousArray($0) }
        )
        self.data = rows
    }

    subscript(i: Int) -> ContiguousArray<Element> {
        data[i]
    }
}
