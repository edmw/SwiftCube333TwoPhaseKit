// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved | MIT License

internal struct SymmetryTransformationTables: @unchecked Sendable {
    // Thread safety: `static let` initialization is guaranteed by the Swift
    // runtime to happen exactly once, even under concurrent first access, and
    // all tables are immutable after generation, so concurrent reads are safe.
    // `@unchecked Sendable` is required because the table storage uses
    // reference types that are not `Sendable` themselves.
    static let shared: SymmetryTransformationTables = {
        let cubieCubeData = CubieCubeData.shared
        return SymmetryTransformationTables(
            tableOfCubeMovements: cubieCubeData.cubeMovement,
            tableOfCubeSymmetries: cubieCubeData.cubeSymmetry,
            mappingForSymmetryInverseComposition: cubieCubeData.symmetryInverseComposition
        )
    }()

    let symmetryMovementTransformation: SymmetryMovementTransformationMatrix
    let compactSymmetryMovementTransformation: CompactSymmetryMovementTransformationTable
    let udSymmetryMovementTransformation: UDSymmetryMovementTransformationMatrix
    let movementSelfSymmetry: MovementSelfSymmetryTable
    let symmetryMovementProhibitions: SymmetryMovementProhibitionsTable

    init(
        tableOfCubeMovements: CubeMovements,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) {
        let prepared = SymmetryTransformationTables.prepare(
            tableOfCubeMovements: tableOfCubeMovements,
            tableOfCubeSymmetries: tableOfCubeSymmetries,
            mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
        )
        self.symmetryMovementTransformation = prepared.symmetryMovementTransformation
        self.compactSymmetryMovementTransformation = prepared.compactSymmetryMovementTransformation
        self.udSymmetryMovementTransformation = prepared.udSymmetryMovementTransformation
        self.movementSelfSymmetry = prepared.movementSelfSymmetry
        self.symmetryMovementProhibitions = prepared.symmetryMovementProhibitions
    }

    // swiftlint: disable function_body_length
    private static func prepare(
        tableOfCubeMovements: CubeMovements,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) -> PreparedTables {
        let symmetryMovementTransformation = SymmetryMovementTransformationMatrixBuilder(0)
        let compactSymmetryMovementTransformation = CompactSymmetryMovementTransformationTableBuilder(0)
        let udSymmetryMovementTransformation = UDSymmetryMovementTransformationMatrixBuilder(0)
        let movementSelfSymmetry = MovementSelfSymmetryTableBuilder(0)
        let symmetryMovementProhibitions = SymmetryMovementProhibitionsTableBuilder(0)

        let cubieCube = CubieCube()
        let moveNumbers = 0..<Constants.numberOfMoves
        let symmetryNumbers = 0..<Constants.numberOfSymmetries

        for moveIndex in moveNumbers {
            for symmetryIndex in symmetryNumbers {
                Math.cornerConjugate(
                    on: tableOfCubeMovements[moveIndex],
                    symmetryIndex: mappingForSymmetryInverseComposition[0][symmetryIndex],
                    into: cubieCube,
                    tableOfCubeSymmetries: tableOfCubeSymmetries,
                    mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition,
                )
                if let moveNumber = moveNumbers.first(where: { tableOfCubeMovements[$0].ca == cubieCube.ca }
                ) {
                    let udMoveIndex = MovePruning[mapFromStandardIndexToUDMove: moveIndex]
                    symmetryMovementTransformation[symmetryIndex][moveIndex] = moveNumber
                    udSymmetryMovementTransformation[symmetryIndex][udMoveIndex.index] =
                        MovePruning[mapFromStandardIndexToUDMove: moveNumber].index
                }
                if symmetryIndex % 2 == 0 {
                    compactSymmetryMovementTransformation[moveIndex << 3 | symmetryIndex >> 1] =
                        symmetryMovementTransformation[symmetryIndex][moveIndex]
                }
            }
        }

        for moveIndex in moveNumbers {
            movementSelfSymmetry[moveIndex] = Self.symmetry(
                on: tableOfCubeMovements[moveIndex],
                tableOfCubeSymmetries: tableOfCubeSymmetries,
                mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition,
            )
            var j = moveIndex
            for s in 0..<48 {
                if symmetryMovementTransformation[s % 16][j] < moveIndex {
                    symmetryMovementProhibitions[s] |= 1 << moveIndex
                }
                if s % 16 == 15 {
                    j = MovePruning[mapURFWithOrientation: 2, andMoveIndex: j].index
                }
            }
        }

        return PreparedTables(
            symmetryMovementTransformation: SymmetryMovementTransformationMatrix(
                buffer: symmetryMovementTransformation.data),
            compactSymmetryMovementTransformation: CompactSymmetryMovementTransformationTable(
                buffer: compactSymmetryMovementTransformation.data),
            udSymmetryMovementTransformation: UDSymmetryMovementTransformationMatrix(
                buffer: udSymmetryMovementTransformation.data),
            movementSelfSymmetry: MovementSelfSymmetryTable(buffer: movementSelfSymmetry.data),
            symmetryMovementProhibitions: SymmetryMovementProhibitionsTable(
                buffer: symmetryMovementProhibitions.data)
        )
    }
    // swiftlint: enable function_body_length

    private static func symmetry(
        on cubieCube: CubieCube,
        tableOfCubeSymmetries: CubeSymmetries,
        mappingForSymmetryInverseComposition: SymmetryInverseCompositions
    ) -> UInt64 {
        let c = CubieCube(copy: cubieCube)
        let d = CubieCube()
        let cperm = c.getSymmetricCornerPermutationIndex() >> 4
        var symmetry: UInt64 = 0
        for urfInv in 0..<6 {
            let cpermx = c.getSymmetricCornerPermutationIndex() >> 4
            if cperm == cpermx {
                for i in 0..<Constants.numberOfSymmetries {
                    Math.cornerConjugate(
                        on: c,
                        symmetryIndex: mappingForSymmetryInverseComposition[0][i],
                        into: d,
                        tableOfCubeSymmetries: tableOfCubeSymmetries,
                        mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
                    )
                    if d.ca == cubieCube.ca {
                        Math.edgeConjugate(
                            on: c,
                            symmetryIndex: mappingForSymmetryInverseComposition[0][i],
                            into: d,
                            tableOfCubeSymmetries: tableOfCubeSymmetries,
                            mappingForSymmetryInverseComposition: mappingForSymmetryInverseComposition
                        )
                        if d.ea == cubieCube.ea {
                            let shift = min((urfInv << 4) | i, 48)
                            symmetry |= 1 << shift
                        }
                    }
                }
            }
            c.urfConjugate()
            if urfInv % 3 == 2 {
                c.invert()
            }
        }
        return symmetry
    }
}

private struct PreparedTables {
    let symmetryMovementTransformation: SymmetryMovementTransformationMatrix
    let compactSymmetryMovementTransformation: CompactSymmetryMovementTransformationTable
    let udSymmetryMovementTransformation: UDSymmetryMovementTransformationMatrix
    let movementSelfSymmetry: MovementSelfSymmetryTable
    let symmetryMovementProhibitions: SymmetryMovementProhibitionsTable
}

// MARK: - Types

internal struct SymmetryMovementTransformationTag: DataMatrixTag {
    static let rows = Constants.numberOfSymmetries
    static let cols = Constants.numberOfMoves
}
internal typealias SymmetryMovementTransformationMatrix = DataMatrix<SymmetryMovementTransformationTag, Int>
// swiftlint:disable:next type_name
internal typealias SymmetryMovementTransformationMatrixBuilder = DataMatrixBuilder<
    SymmetryMovementTransformationTag, Int
>

internal struct CompactSymmetryMovementTransformationTag: DataTableTag {
    static let size = Constants.numberOfSymmetries / 2 * Constants.numberOfMoves
}
internal typealias CompactSymmetryMovementTransformationTable = DataTable<
    CompactSymmetryMovementTransformationTag, Int
>
// swiftlint:disable:next type_name
internal typealias CompactSymmetryMovementTransformationTableBuilder = DataTableBuilder<
    CompactSymmetryMovementTransformationTag, Int
>

internal struct UDSymmetryMovementTransformationTag: DataMatrixTag {
    static let rows = Constants.numberOfSymmetries
    static let cols = Constants.numberOfMoves
}
internal typealias UDSymmetryMovementTransformationMatrix = DataMatrix<
    UDSymmetryMovementTransformationTag, Int
>
// swiftlint:disable:next type_name
internal typealias UDSymmetryMovementTransformationMatrixBuilder = DataMatrixBuilder<
    UDSymmetryMovementTransformationTag, Int
>

internal struct MovementSelfSymmetryTag: DataTableTag {
    static let size = Constants.numberOfMoves
}
internal typealias MovementSelfSymmetryTable = DataTable<MovementSelfSymmetryTag, UInt64>
internal typealias MovementSelfSymmetryTableBuilder = DataTableBuilder<MovementSelfSymmetryTag, UInt64>

internal struct SymmetryMovementProhibitionsTag: DataTableTag {
    static let size = 48
}
internal typealias SymmetryMovementProhibitionsTable = DataTable<SymmetryMovementProhibitionsTag, Int>
internal typealias SymmetryMovementProhibitionsTableBuilder = DataTableBuilder<
    SymmetryMovementProhibitionsTag, Int
>
