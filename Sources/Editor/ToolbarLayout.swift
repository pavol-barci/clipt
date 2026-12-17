import CoreGraphics
import ToolAPI

enum ToolbarItem: Hashable, Sendable {
    case tool(ToolID)
    case group(ToolGroup)

    var storageID: String {
        switch self {
        case .tool(let id): "tool.\(id.rawValue)"
        case .group(let group): "group.\(group.rawValue)"
        }
    }

    init?(storageID: String) {
        if storageID.hasPrefix("tool.") {
            let raw = String(storageID.dropFirst("tool.".count))
            guard !raw.isEmpty else { return nil }
            self = .tool(ToolID(rawValue: raw))
        } else if storageID.hasPrefix("group."), let group = ToolGroup(rawValue: String(storageID.dropFirst("group.".count))) {
            self = .group(group)
        } else {
            return nil
        }
    }
}

struct ToolbarLayout: Equatable {
    private(set) var order: [ToolbarItem]
    private(set) var hiddenSet: Set<ToolbarItem>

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

    init(registryItems: [ToolbarItem], storedOrder: [String] = [], storedHidden: [String] = []) {
        var known: [ToolbarItem] = []
        for id in storedOrder {
            if let item = ToolbarItem(storageID: id), registryItems.contains(item), !known.contains(item) {
                known.append(item)
            }
        }
        known += registryItems.filter { !known.contains($0) }
        let hidden = Set(storedHidden.compactMap(ToolbarItem.init(storageID:))).intersection(registryItems)
        order = known.filter { !hidden.contains($0) } + known.filter { hidden.contains($0) }
        hiddenSet = hidden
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
        guard order.contains(item), !hiddenSet.contains(item) else { return }
        hiddenSet.insert(item)
        let rest = hidden.filter { $0 != item }
        order = visible + [item] + rest
    }

    mutating func show(_ item: ToolbarItem) {
        guard hiddenSet.contains(item) else { return }
        hiddenSet.remove(item)
        order = visible.filter { $0 != item } + [item] + hidden
    }

    mutating func move(_ item: ToolbarItem, toVisibleIndex index: Int) {
        var items = visible
        guard let from = items.firstIndex(of: item) else { return }
        items.remove(at: from)
        items.insert(item, at: min(max(index, 0), items.count))
        order = items + hidden
    }

    mutating func reset(to registryItems: [ToolbarItem]) {
        order = registryItems
        hiddenSet = []
    }

    static func targetIndex(dragX: CGFloat, otherMids: [CGFloat]) -> Int {
        otherMids.filter { $0 < dragX }.count
    }
}
