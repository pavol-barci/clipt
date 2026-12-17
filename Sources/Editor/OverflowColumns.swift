import Annotation
import CoreGraphics

enum OverflowColumns {
    static func height(_ entry: OverflowEntry, isFirst: Bool, hasCustomColour: Bool) -> CGFloat {
        switch entry {
        case .section:
            isFirst ? 20 : 29
        case .groupHeader:
            22
        case .tool:
            32
        case .control(.width):
            32 * CGFloat(Style.widths.count)
        case .control(.colour):
            hasCustomColour ? 182 : 138
        case .control:
            32
        }
    }

    static func split(_ entries: [OverflowEntry], limit: CGFloat, height: (OverflowEntry, Bool) -> CGFloat) -> [[OverflowEntry]] {
        func total(_ column: ArraySlice<OverflowEntry>) -> CGFloat {
            column.enumerated().reduce(0) { sum, pair in sum + height(pair.element, pair.offset == 0) }
        }
        guard entries.count > 1, total(entries[...]) > limit else { return [entries] }
        let sectionCuts = entries.indices.dropFirst().filter { entries[$0].isSection }
        let cuts = sectionCuts.isEmpty ? entries.indices.dropFirst().filter { !entries[$0 - 1].isHeader } : sectionCuts
        guard let best = cuts.min(by: { a, b in
            max(total(entries[..<a]), total(entries[a...])) < max(total(entries[..<b]), total(entries[b...]))
        }) else { return [entries] }
        return [Array(entries[..<best]), Array(entries[best...])]
    }
}

extension OverflowEntry {
    var isSection: Bool {
        if case .section = self { true } else { false }
    }

    var isHeader: Bool {
        switch self {
        case .section, .groupHeader: true
        default: false
        }
    }
}
