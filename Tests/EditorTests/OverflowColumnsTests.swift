import CoreGraphics
import Testing
import ToolAPI
@testable import Editor

@Suite struct OverflowColumnsTests {
    func rows(_ prefix: String, _ count: Int) -> [OverflowEntry] {
        (0..<count).map { .tool(ToolID(rawValue: "\(prefix)\($0)")) }
    }

    func height(_ entry: OverflowEntry, _ first: Bool) -> CGFloat {
        entry.isSection ? (first ? 20 : 29) : 32
    }

    @Test func fitsInOneColumn() {
        let entries: [OverflowEntry] = [.section(.tools)] + rows("a", 2)
        #expect(OverflowColumns.split(entries, limit: 440, height: height) == [entries])
    }

    @Test func splitsAtTheBalancedSectionBoundary() {
        let a: [OverflowEntry] = [.section(.tools)] + rows("a", 6)
        let b: [OverflowEntry] = [.section(.style)] + rows("b", 2)
        let c: [OverflowEntry] = [.section(.history)] + rows("c", 5)
        let columns = OverflowColumns.split(a + b + c, limit: 300, height: height)
        #expect(columns == [a, b + c])
    }

    @Test func neverSplitsASection() {
        let a: [OverflowEntry] = [.section(.tools)] + rows("a", 9)
        let b: [OverflowEntry] = [.section(.output)] + rows("b", 9)
        let columns = OverflowColumns.split(a + b, limit: 440, height: height)
        #expect(columns.count == 2 && columns[1].first == .section(.output))
    }

    @Test func splitsInsideASingleTallSection() {
        let entries: [OverflowEntry] = [.section(.tools)] + rows("a", 20)
        let columns = OverflowColumns.split(entries, limit: 440, height: height)
        #expect(columns.count == 2)
        #expect(columns[0].count == 11 && columns[1].count == 10)
        #expect(columns[1].first?.isHeader == false)
    }

    @Test func colourHeightCountsTheCustomRow() {
        #expect(OverflowColumns.height(.control(.colour), isFirst: true, hasCustomColour: true) == 182)
        #expect(OverflowColumns.height(.control(.colour), isFirst: true, hasCustomColour: false) == 138)
    }
}
