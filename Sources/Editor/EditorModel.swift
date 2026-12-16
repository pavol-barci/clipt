import Annotation
import CliptCore
import CoreGraphics
import Foundation
import Observation
import ToolAPI

enum ToolbarMenu: Sendable {
    case shapes
    case width
    case color
}

@MainActor
@Observable
final class EditorModel {
    let tools: ToolRegistry
    var document = Document()
    var currentTool: ToolID
    var lastShapeID: ToolID
    var style: Style
    var customColor: StyleColor?
    var hoverColor: StyleColor?
    var openMenu: ToolbarMenu?
    var draft: (any Annotation)?
    @ObservationIgnored private var draftTool: (any Tool)?
    @ObservationIgnored private let now: () -> Date
    @ObservationIgnored private var lastDismissal: (menu: ToolbarMenu, at: Date)?
    @ObservationIgnored var onCommand: (@MainActor (EditorCommand) -> Void)?
    @ObservationIgnored var onToolbarInteraction: (@MainActor () -> Void)?
    @ObservationIgnored var onMoreColors: (@MainActor () -> Void)?

    init(tools: ToolRegistry, pixelsPerPoint: CGFloat, preferences: EditorPreferences = .defaults, now: @escaping () -> Date = Date.init) {
        self.tools = tools
        self.now = now
        let defaults = EditorPreferences.defaults
        let shapes = tools.descriptors.filter { $0.group == .shapes }
        let fallbackShape = shapes.first(where: { $0.id.rawValue == defaults.shapeToolID })?.id ?? shapes.first?.id ?? tools.first.descriptor.id
        currentTool = tools.tool(for: ToolID(rawValue: preferences.toolID))?.descriptor.id ?? tools.first.descriptor.id
        lastShapeID = shapes.first(where: { $0.id.rawValue == preferences.shapeToolID })?.id ?? fallbackShape
        let color = StyleColor(hex: preferences.colorHex) ?? StyleColor(hex: defaults.colorHex) ?? StyleColor.presets[0]
        customColor = preferences.customColorHex.flatMap { StyleColor(hex: $0) }
        let widthIndex = min(max(preferences.widthIndex, 0), Style.widths.count - 1)
        style = Style(color: color, widthIndex: widthIndex, pixelsPerPoint: pixelsPerPoint)
        if let tool = tools.tool(for: currentTool), tool.descriptor.group == .shapes {
            lastShapeID = currentTool
        }
    }

    var canUndo: Bool { document.canUndo }
    var canRedo: Bool { document.canRedo }

    var activeTool: any Tool {
        tools.tool(for: currentTool) ?? tools.first
    }

    var toolbarTools: [ToolDescriptor] {
        tools.descriptors.filter { $0.group == nil }
    }

    var shapeTools: [ToolDescriptor] {
        tools.descriptors.filter { $0.group == .shapes }
    }

    var lastShape: ToolDescriptor? {
        shapeTools.first { $0.id == lastShapeID }
    }

    var isShapeCurrent: Bool {
        shapeTools.contains { $0.id == currentTool }
    }

    var annotationsToDraw: [any Annotation] {
        draft.map { document.items + [$0] } ?? document.items
    }

    var preferences: EditorPreferences {
        EditorPreferences(
            toolID: currentTool.rawValue,
            shapeToolID: lastShapeID.rawValue,
            colorHex: style.color.hex,
            customColorHex: customColor?.hex,
            widthIndex: style.clampedWidthIndex
        )
    }

    func selectTool(_ id: ToolID) {
        guard let tool = tools.tool(for: id) else { return }
        currentTool = id
        if tool.descriptor.group == .shapes {
            lastShapeID = id
        }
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
        action()
        onToolbarInteraction?()
    }

    func beginDraft(at point: CGPoint, modifiers: ToolModifiers) {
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
        }
    }
}
