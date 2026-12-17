import AppKit
import Annotation
import CliptCore
import CoreGraphics
import Foundation
import Observation
import ToolAPI

enum ToolbarMenu: Equatable, Sendable {
    case group(ToolGroup)
    case width
    case color
    case overflow
}

enum OverflowEntry: Hashable {
    case section(ToolbarSection)
    case groupHeader(ToolGroup)
    case tool(ToolID)
    case control(ToolbarControl)
}

@MainActor
@Observable
final class EditorModel {
    let tools: ToolRegistry
    var document = Document()
    var currentTool: ToolID
    var lastToolIDs: [ToolGroup: ToolID] = [:]
    var style: Style
    var customColor: StyleColor?
    var hoverColor: StyleColor?
    var openMenu: ToolbarMenu?
    var draft: (any Annotation)?
    var textDraft: TextNote?
    var hovered: String?
    var layout: ToolbarLayout
    var isEditingToolbar = false
    var selectTextToggle = false
    var optionHeld = false
    var liveTextPhase: LiveTextPhase = .idle
    var analysedRevision: Int?
    @ObservationIgnored var wasSelectingText = false
    @ObservationIgnored var onSelectTextChanged: (@MainActor () -> Void)?
    @ObservationIgnored var onDocumentChanged: (@MainActor () -> Void)?
    var draggingItem: ToolbarItem?
    @ObservationIgnored var itemMids: [ToolbarItem: CGFloat] = [:]
    @ObservationIgnored var onEditingChanged: (@MainActor () -> Void)?
    @ObservationIgnored var editingEndedAt: Date?
    var tip: ToolbarTip?
    @ObservationIgnored var pendingTip: ToolbarTip?
    @ObservationIgnored var tipHiddenAt: Date?
    @ObservationIgnored var scheduleTip: (@MainActor (String) -> Void)?
    @ObservationIgnored var onTipChanged: (@MainActor (ToolbarTip?) -> Void)?
    @ObservationIgnored private var draftTool: (any Tool)?
    @ObservationIgnored private var textTool: (any Tool)?
    @ObservationIgnored let now: () -> Date
    @ObservationIgnored private var lastDismissal: (menu: ToolbarMenu, at: Date)?
    @ObservationIgnored var onCommand: (@MainActor (EditorCommand) -> Void)?
    @ObservationIgnored var onToolbarInteraction: (@MainActor () -> Void)?
    @ObservationIgnored var onMoreColors: (@MainActor () -> Void)?
    @ObservationIgnored var onCommitPendingText: (@MainActor () -> Void)?
    @ObservationIgnored weak var shareAnchor: NSView?

    init(tools: ToolRegistry, pixelsPerPoint: CGFloat, preferences: EditorPreferences = .defaults, now: @escaping () -> Date = Date.init) {
        self.tools = tools
        self.now = now
        layout = ToolbarLayout(defaultOrder: ToolbarLayout.defaultOrder(tools), storedOrder: preferences.toolbarOrder, storedHidden: preferences.toolbarHidden)
        let defaults = EditorPreferences.defaults
        currentTool = tools.tool(for: ToolID(rawValue: preferences.toolID))?.descriptor.id ?? tools.first.descriptor.id
        let color = (StyleColor(hex: preferences.colorHex) ?? StyleColor(hex: defaults.colorHex) ?? StyleColor.presets[0]).updatedPreset
        customColor = preferences.customColorHex.flatMap { StyleColor(hex: $0) }
        let widthIndex = min(max(preferences.widthIndex, 0), Style.widths.count - 1)
        style = Style(color: color, widthIndex: widthIndex, pixelsPerPoint: pixelsPerPoint)
        for group in ToolGroup.allCases {
            let members = tools.descriptors.filter { $0.group == group }
            let wanted: [String] = switch group {
            case .shapes: [preferences.shapeToolID, defaults.shapeToolID]
            case .hide: [preferences.hideToolID, defaults.hideToolID]
            }
            let chosen = wanted.lazy.compactMap { id in members.first { $0.id.rawValue == id } }.first ?? members.first
            if let chosen {
                lastToolIDs[group] = chosen.id
            }
        }
        if let group = tools.tool(for: currentTool)?.descriptor.group {
            lastToolIDs[group] = currentTool
        }
    }

    var canUndo: Bool { document.canUndo }
    var canRedo: Bool { document.canRedo }

    var activeTool: any Tool {
        tools.tool(for: currentTool) ?? tools.first
    }

    var lastShapeID: ToolID {
        lastToolIDs[.shapes] ?? tools.first.descriptor.id
    }

    var toolbarItems: [ToolbarItem] {
        layout.visible
    }

    var hiddenItems: [ToolbarItem] {
        layout.hidden
    }

    var overflowEntries: [OverflowEntry] {
        ToolbarSection.allCases.flatMap { section -> [OverflowEntry] in
            let items = hiddenItems.filter { $0.section == section }
            guard !items.isEmpty else { return [] }
            return [.section(section)] + items.flatMap { item -> [OverflowEntry] in
                switch item {
                case .tool(let id):
                    [.tool(id)]
                case .group(let group):
                    [.groupHeader(group)] + tools(in: group).map { .tool($0.id) }
                case .control(let control):
                    [.control(control)]
                case .divider, .space:
                    []
                }
            }
        }
    }

    var isCurrentHidden: Bool {
        let hidden = layout.hiddenSet
        if hidden.contains(.tool(currentTool)) {
            return true
        }
        if let group = descriptor(currentTool)?.group {
            return hidden.contains(.group(group))
        }
        return false
    }

    func beginEditingToolbar() {
        onCommitPendingText?()
        openMenu = nil
        hideTip()
        hovered = nil
        draft = nil
        draftTool = nil
        isEditingToolbar = true
        selectTextMayHaveChanged()
        onEditingChanged?()
    }

    func endEditingToolbar() {
        guard isEditingToolbar else { return }
        isEditingToolbar = false
        draggingItem = nil
        editingEndedAt = now()
        selectTextMayHaveChanged()
        onEditingChanged?()
    }

    var acceptsToolbarCopy: Bool {
        editingEndedAt.map { now().timeIntervalSince($0) >= 0.4 } ?? true
    }

    func hideItem(_ item: ToolbarItem) {
        layout.hide(item)
    }

    func showItem(_ item: ToolbarItem) {
        layout.show(item)
    }

    func resetToolbar() {
        layout.reset(to: ToolbarLayout.defaultOrder(tools))
    }

    func dragItem(_ item: ToolbarItem, toX x: CGFloat) {
        draggingItem = item
        let mids = layout.visible.filter { $0 != item }.compactMap { itemMids[$0] }
        layout.move(item, toVisibleIndex: ToolbarLayout.targetIndex(dragX: x, otherMids: mids))
    }

    func endItemDrag() {
        draggingItem = nil
    }

    func descriptor(_ id: ToolID) -> ToolDescriptor? {
        tools.tool(for: id)?.descriptor
    }

    func tools(in group: ToolGroup) -> [ToolDescriptor] {
        tools.descriptors.filter { $0.group == group }
    }

    func lastTool(in group: ToolGroup) -> ToolDescriptor? {
        lastToolIDs[group].flatMap { descriptor($0) }
    }

    func isCurrent(_ group: ToolGroup) -> Bool {
        descriptor(currentTool)?.group == group
    }

    var annotationsToDraw: [any Annotation] {
        draft.map { document.items + [$0] } ?? document.items
    }

    var preferences: EditorPreferences {
        EditorPreferences(
            toolID: currentTool.rawValue,
            shapeToolID: lastToolIDs[.shapes]?.rawValue ?? EditorPreferences.defaults.shapeToolID,
            colorHex: style.color.hex,
            customColorHex: customColor?.hex,
            widthIndex: style.clampedWidthIndex,
            hideToolID: lastToolIDs[.hide]?.rawValue ?? EditorPreferences.defaults.hideToolID,
            toolbarOrder: layout.storedOrder,
            toolbarHidden: layout.storedHidden
        )
    }

    func selectTool(_ id: ToolID) {
        guard let tool = tools.tool(for: id) else { return }
        currentTool = id
        if let group = tool.descriptor.group {
            lastToolIDs[group] = id
        }
        leaveSelectText()
    }

    func selectWidth(_ index: Int) {
        style.widthIndex = min(max(index, 0), Style.widths.count - 1)
    }

    func selectColor(_ color: StyleColor) {
        style.color = color
        if !StyleColor.presets.contains(color) {
            customColor = color
        }
    }

    func takeHoverColor() {
        guard let hoverColor else { return }
        selectColor(hoverColor)
    }

    func setHoverColor(_ color: StyleColor?) {
        if hoverColor != color {
            hoverColor = color
        }
    }

    func toggle(_ menu: ToolbarMenu) {
        if openMenu == nil, let dismissal = lastDismissal, dismissal.menu == menu, now().timeIntervalSince(dismissal.at) < 0.3 {
            lastDismissal = nil
            return
        }
        lastDismissal = nil
        openMenu = openMenu == menu ? nil : menu
    }

    func menuDismissed(_ menu: ToolbarMenu) {
        guard openMenu == menu else { return }
        openMenu = nil
        lastDismissal = (menu, now())
    }

    func dismissMenu() -> Bool {
        guard openMenu != nil else { return false }
        openMenu = nil
        return true
    }

    func fromToolbar(_ action: () -> Void) {
        hideTip()
        action()
        onToolbarInteraction?()
    }

    func placeText(at point: CGPoint) {
        guard !isEditingToolbar, !isSelectingText else { return }
        let tool = activeTool
        guard tool.interaction == .placeText, let note = tool.begin(at: point, style: style, modifiers: []) as? TextNote else { return }
        textTool = tool
        textDraft = note
        selectTextMayHaveChanged()
    }

    func commitText(_ string: String) {
        guard var note = textDraft, let tool = textTool else { return }
        note.text = string
        textDraft = nil
        textTool = nil
        if let finished = tool.finish(note) {
            document.add(finished)
            onDocumentChanged?()
        }
        selectTextMayHaveChanged()
    }

    func cancelText() {
        textDraft = nil
        textTool = nil
        selectTextMayHaveChanged()
    }

    func prepareForOutput() {
        guard textDraft != nil else { return }
        onCommitPendingText?()
    }

    func beginDraft(at point: CGPoint, modifiers: ToolModifiers) {
        guard !isEditingToolbar, !isSelectingText else { return }
        let tool = activeTool
        draftTool = tool
        draft = tool.begin(at: point, style: style, modifiers: modifiers)
    }

    func moveDraft(to point: CGPoint, modifiers: ToolModifiers) {
        guard let tool = draftTool, let current = draft else { return }
        draft = tool.update(current, to: point, modifiers: modifiers)
    }

    func endDraft(at point: CGPoint, modifiers: ToolModifiers) {
        guard let tool = draftTool, let current = draft else { return }
        let updated = tool.update(current, to: point, modifiers: modifiers)
        draft = nil
        draftTool = nil
        if let finished = tool.finish(updated) {
            document.add(finished)
            onDocumentChanged?()
        }
        selectTextMayHaveChanged()
    }
}
