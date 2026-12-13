// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

// Mutable scratch types used only while generating the lookup tables.
// Generation fills one of these buffers and then builds the immutable storage
// type from it. Builders are never stored, shared, or handed to the solver.

// MARK: - Pruning bit packing

// 4-bit-per-entry packing shared by the immutable PruningTable (reads) and
// the PruningTableBuilder (writes).
enum PruningTableBits {
    @inline(__always)
    static func get(_ data: ContiguousArray<Int>, _ index: Int) -> Int {
        let word = index >> 3  // index / 8
        let shift = (index & 7) << 2  // (index mod 8) * 4
        return (data[word] >> shift) & 0xF  // extract 4 bits
    }

    @inline(__always)
    static func set(_ data: inout ContiguousArray<Int>, _ index: Int, _ value: Int) {
        let word = index >> 3  // index / 8
        let shift = (index & 7) << 2  // (index mod 8) * 4
        var tmp = data[word]  // exclusivity safe
        tmp ^= value << shift
        data[word] = tmp
    }

    @inline(__always)
    static func clear(_ data: inout ContiguousArray<Int>, for length: Int) {
        for i in 0..<length {
            data[i] = 0x11111111
        }
    }

    @inline(__always)
    static func mask(_ data: inout ContiguousArray<Int>, with mask: Int) {
        for i in 0..<data.count {
            var val = data[i] ^ mask
            val &= val >> 1
            data[i] += val & (val >> 2) & 0x11111111
        }
    }
}

// MARK: - DataTable builder

internal final class DataTableBuilder<Tag: DataTableTag, Element> {
    var data: ContiguousArray<Element>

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

    subscript(i: Int) -> Element {
        get { data[i] }
        set { data[i] = newValue }
    }
}

// MARK: - DataMatrix builder

internal final class DataMatrixBuilder<Tag: DataMatrixTag, Element> {
    var data: ContiguousArray<ContiguousArray<Element>>

    init(_ value: Element) where Element: ExpressibleByIntegerLiteral {
        data = ContiguousArray(
            repeating: ContiguousArray(repeating: value, count: Tag.cols),
            count: Tag.rows
        )
    }

    subscript(i: Int) -> ContiguousArray<Element> {
        get { data[i] }
        set { data[i] = newValue }
    }
}

// MARK: - DataMatrixFlat builder

internal final class DataMatrixFlatBuilder<Tag: DataMatrixTag, Element> {
    var data: ContiguousArray<Element>

    init(_ value: Element) where Element: ExpressibleByIntegerLiteral {
        data = ContiguousArray(repeating: value, count: Tag.rows * Tag.cols)
    }

    @inline(__always)
    subscript(row: Int, col: Int) -> Element {
        get { data[row * Tag.cols + col] }
        set { data[row * Tag.cols + col] = newValue }
    }
}

// MARK: - PruningTable builder

internal final class PruningTableBuilder<Tag: DataTableTag> {
    var data: ContiguousArray<Int>

    init(_ value: Int) {
        data = ContiguousArray(repeating: value, count: Tag.size)
    }

    @inline(__always)
    subscript(i: Int) -> Int {
        get { data[i] }
        set { data[i] = newValue }
    }

    @inline(__always)
    func clear(for length: Int) {
        PruningTableBits.clear(&data, for: length)
    }

    @inline(__always)
    func mask(with mask: Int) {
        PruningTableBits.mask(&data, with: mask)
    }

    @inline(__always)
    func set(_ index: Int, _ value: Int) {
        PruningTableBits.set(&data, index, value)
    }

    @inline(__always)
    func get(_ index: Int) -> Int {
        PruningTableBits.get(data, index)
    }
}
