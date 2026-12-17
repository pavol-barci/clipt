import CoreGraphics
import ToolAPI

enum ToolbarControl: String, CaseIterable, Sendable {
    case selectText, width, colour, pointerColour, undo, redo, share, save, copy

    var section: ToolbarSection {
        switch self {
        case .selectText: .tools
        case .width, .colour, .pointerColour: .style
        case .undo, .redo: .history
        case .share, .save, .copy: .output
        }
    }
}

enum ToolbarSection: CaseIterable, Sendable {
    case tools, style, history, output

    var title: String {
        switch self {
        case .tools: "Tools"
        case .style: "Style"
        case .history: "History"
        case .output: "Output"
        }
    }
}

enum ToolbarItem: Hashable, Sendable {
    case tool(ToolID)
    case group(ToolGroup)
    case control(ToolbarControl)
    case divider(Int)
    case space

    static let dividerNumbers = [1, 2]

    var storageID: String {
        switch self {
        case .tool(let id): "tool.\(id.rawValue)"
        case .group(let group): "group.\(group.rawValue)"
        case .control(let control): "control.\(control.rawValue)"
        case .divider(let number): "divider.\(number)"
        case .space: "space"
        }
    }

    init?(storageID: String) {
        if storageID.hasPrefix("tool.") {
            let raw = String(storageID.dropFirst("tool.".count))
            guard !raw.isEmpty else { return nil }
            self = .tool(ToolID(rawValue: raw))
        } else if storageID.hasPrefix("group."), let group = ToolGroup(rawValue: String(storageID.dropFirst("group.".count))) {
            self = .group(group)
        } else if storageID.hasPrefix("control."), let control = ToolbarControl(rawValue: String(storageID.dropFirst("control.".count))) {
            self = .control(control)
        } else if storageID.hasPrefix("divider."), let number = Int(storageID.dropFirst("divider.".count)), Self.dividerNumbers.contains(number) {
            self = .divider(number)
        } else if storageID == "space" {
            self = .space
        } else {
            return nil
        }
    }

    var section: ToolbarSection? {
        switch self {
        case .tool, .group: .tools
        case .control(let control): control.section
        case .divider, .space: nil
        }
    }

    var isTool: Bool {
        switch self {
        case .tool, .group: true
        default: false
        }
    }

    var isDivider: Bool {
        if case .divider = self { true } else { false }
    }

    var canHide: Bool {
        switch self {
        case .divider, .space: false
        default: true
        }
    }
}

struct ToolbarLayout: Equatable {
    private(set) var order: [ToolbarItem]
    private(set) var hiddenSet: Set<ToolbarItem>
    private let defaults: [ToolbarItem]

    static func registryItems(_ tools: ToolRegistry) -> [ToolbarItem] {
        var items: [ToolbarItem] = []
        for descriptor in tools.descriptors {
            if let group = descriptor.group {
                if !items.contains(.group(group)) {
                    items.append(.group(group))
                }
            } else {
                items.append(.tool(descriptor.id))
            }
        }
        return items
    }

    static let controlOrder: [ToolbarItem] = [
        .control(.selectText), .divider(1), .control(.width), .control(.colour), .control(.pointerColour), .divider(2),
        .control(.undo), .control(.redo), .space, .control(.share), .control(.save), .control(.copy),
    ]

    static func defaultOrder(_ tools: ToolRegistry) -> [ToolbarItem] {
        registryItems(tools) + controlOrder
    }

    static func merged(_ items: [ToolbarItem], into defaultOrder: [ToolbarItem]) -> [ToolbarItem] {
        var result = items.filter { defaultOrder.contains($0) }
        for item in defaultOrder where !result.contains(item) {
            result = place(item, in: result, defaults: defaultOrder)
        }
        return result
    }

    init(defaultOrder: [ToolbarItem], storedOrder: [String] = [], storedHidden: [String] = []) {
        var stored: [ToolbarItem] = []
        for id in storedOrder {
            if let item = ToolbarItem(storageID: id), !stored.contains(item) {
                stored.append(item)
            }
        }
        let known = Self.merged(stored, into: defaultOrder)
        let hidden = Set(storedHidden.compactMap(ToolbarItem.init(storageID:)).filter(\.canHide)).intersection(defaultOrder)
        order = known.filter { !hidden.contains($0) } + known.filter { hidden.contains($0) }
        hiddenSet = hidden
        defaults = defaultOrder
    }

    var visible: [ToolbarItem] {
        order.filter { !hiddenSet.contains($0) }
    }

    var hidden: [ToolbarItem] {
        order.filter { hiddenSet.contains($0) }
    }

    var storedOrder: [String] {
        order.map(\.storageID)
    }

    var storedHidden: [String] {
        hidden.map(\.storageID)
    }

    mutating func hide(_ item: ToolbarItem) {
        guard item.canHide, order.contains(item), !hiddenSet.contains(item) else { return }
        hiddenSet.insert(item)
        let rest = hidden.filter { $0 != item }
        order = visible + [item] + rest
    }

    mutating func show(_ item: ToolbarItem) {
        guard hiddenSet.contains(item) else { return }
        hiddenSet.remove(item)
        let shown = visible.filter { $0 != item }
        order = Self.place(item, in: shown, defaults: defaults) + hidden
    }

    mutating func move(_ item: ToolbarItem, toVisibleIndex index: Int) {
        var items = visible
        guard let from = items.firstIndex(of: item) else { return }
        items.remove(at: from)
        items.insert(item, at: min(max(index, 0), items.count))
        order = items + hidden
    }

    mutating func reset(to defaultOrder: [ToolbarItem]) {
        order = defaultOrder
        hiddenSet = []
    }

    static func place(_ item: ToolbarItem, in items: [ToolbarItem], defaults: [ToolbarItem]) -> [ToolbarItem] {
        guard let index = defaults.firstIndex(of: item) else { return items + [item] }
        let before = Set(defaults[..<index])
        var result = items
        let anchor = result.lastIndex { before.contains($0) }
        result.insert(item, at: anchor.map { $0 + 1 } ?? 0)
        return result
    }

    static func drawn(_ items: [ToolbarItem]) -> [ToolbarItem] {
        var result: [ToolbarItem] = []
        for (index, item) in items.enumerated() {
            if item.isDivider {
                guard let previous = result.last, !previous.isDivider, previous != .space else { continue }
                guard let next = items[(index + 1)...].first(where: { !$0.isDivider }), next != .space else { continue }
            }
            result.append(item)
        }
        return result
    }

    static func targetIndex(dragX: CGFloat, otherMids: [CGFloat]) -> Int {
        otherMids.filter { $0 < dragX }.count
    }
}
