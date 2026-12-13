// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved

internal final class PruningTable<Tag: DataTableTag>: DataTable<Tag, Int> {
    var count: Int {
        return data.count
    }

    @inline(__always)
    func get(_ index: Int) -> Int {
        PruningTableBits.get(data, index)
    }
}
