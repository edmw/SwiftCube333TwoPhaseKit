// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved

internal protocol DataTableTag {
    static var size: Int { get }
}

internal class DataTable<Tag: DataTableTag, Element>: ExpressibleByArrayLiteral {
    let data: ContiguousArray<Element>

    init(_ value: Element) {
        data = ContiguousArray(repeating: value, count: Tag.size)
    }

    init(_ factory: () -> Element) {
        var arr = ContiguousArray<Element>()
        arr.reserveCapacity(Tag.size)
        for _ in 0..<Tag.size {
            arr.append(factory())
        }
        data = arr
    }

    init(buffer: ContiguousArray<Element>) {
        precondition(buffer.count == Tag.size, "DataTable buffer size mismatch")
        data = buffer
    }

    required init(arrayLiteral elements: Element...) {
        self.data = ContiguousArray(elements)
    }

    subscript(i: Int) -> Element {
        data[i]
    }

    func enumerated() -> EnumeratedSequence<ContiguousArray<Element>> {
        return data.enumerated()
    }
}
