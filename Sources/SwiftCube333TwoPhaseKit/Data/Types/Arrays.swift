// SwiftCube333TwoPhaseKit | Michael Baumgärtner | © 2025 | All rights reserved

internal protocol IntArray1D: RandomAccessCollection
where Element == Int, Index == Int {}

internal protocol UInt8Array1D: RandomAccessCollection
where Element == UInt8, Index == Int {}

internal protocol UInt16Array1D: RandomAccessCollection
where Element == UInt16, Index == Int {}

internal protocol IntArray2D: RandomAccessCollection
where
    Element: RandomAccessCollection, Index == Int,
    Element.Element == Int, Element.Index == Int
{}

internal protocol UInt16Array2D: RandomAccessCollection
where
    Element: RandomAccessCollection, Index == Int,
    Element.Element == UInt16, Element.Index == Int
{}

extension Array: IntArray1D where Element == Int {}
extension Array: UInt8Array1D where Element == UInt8 {}
extension Array: UInt16Array1D where Element == UInt16 {}

extension ContiguousArray: IntArray1D where Element == Int {}
extension ContiguousArray: UInt8Array1D where Element == UInt8 {}
extension ContiguousArray: UInt16Array1D where Element == UInt16 {}

extension Array: IntArray2D
where Element: RandomAccessCollection, Element.Element == Int, Element.Index == Int {}
extension Array: UInt16Array2D
where Element: RandomAccessCollection, Element.Element == UInt16, Element.Index == Int {}

extension ContiguousArray: IntArray2D
where Element: RandomAccessCollection, Element.Element == Int, Element.Index == Int {}
extension ContiguousArray: UInt16Array2D
where Element: RandomAccessCollection, Element.Element == UInt16, Element.Index == Int {}
