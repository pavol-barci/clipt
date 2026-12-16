import Annotation
import CliptCore
import CoreGraphics
import Foundation
import Testing
import ToolAPI
import StandardTools
@testable import Editor

@MainActor
@Suite struct EditorModelTests {
    let registry = try! ToolRegistry([BrushTool(), RectangleTool(), EllipseTool(), CircleTool(), ArrowTool()])

    func model(_ preferences: EditorPreferences = .defaults) -> EditorModel {
        EditorModel(tools: registry, pixelsPerPoint: 1, preferences: preferences)
    }

    @Test func toolKeyMidDragKeepsTheDraftTool() {
        let m = model()
        m.selectTool(BrushTool.descriptor.id)
        m.beginDraft(at: .zero, modifiers: [])
        m.selectTool(RectangleTool.descriptor.id)
        m.moveDraft(to: CGPoint(x: 20, y: 0), modifiers: [])
        m.endDraft(at: CGPoint(x: 30, y: 0), modifiers: [])
        #expect(m.document.items.last is Stroke)
        #expect(m.draft == nil)
    }

    @Test func shortDragAddsNothing() {
        let m = model()
        m.selectTool(RectangleTool.descriptor.id)
        m.beginDraft(at: .zero, modifiers: [])
        m.endDraft(at: CGPoint(x: 2, y: 0), modifiers: [])
        #expect(m.document.items.isEmpty)
        #expect(!m.canUndo)
    }

    @Test func shapeDragAddsAShape() {
        let m = model()
        m.selectTool(ArrowTool.descriptor.id)
        m.beginDraft(at: .zero, modifiers: [])
        m.moveDraft(to: CGPoint(x: 20, y: 5), modifiers: [])
        m.endDraft(at: CGPoint(x: 40, y: 10), modifiers: [.shift])
        let shape = m.document.items.last as? Shape
        #expect(shape?.kind == .arrow && shape?.constrained == true)
    }

    @Test func tabWithoutHoverDoesNothing() {
        let m = model()
        let before = m.style.color
        m.takeHoverColor()
        #expect(m.style.color == before)
        #expect(m.customColor == nil)
    }

    @Test func tabTakesHoveredColourAndRemembersCustom() throws {
        let m = model()
        m.hoverColor = StyleColor(hex: "#112233")
        m.takeHoverColor()
        #expect(m.style.color.hex == "#112233")
        #expect(m.customColor?.hex == "#112233")
        m.hoverColor = StyleColor.presets[5]
        m.takeHoverColor()
        #expect(m.style.color == StyleColor.presets[5])
        #expect(m.customColor?.hex == "#112233")
    }

    @Test func widthSelectionClamps() {
        let m = model()
        m.selectWidth(9)
        #expect(m.style.widthIndex == 5)
        m.selectWidth(-1)
        #expect(m.style.widthIndex == 0)
    }

    @Test func choosingAShapeRemembersIt() {
        let m = model()
        #expect(m.lastShapeID == RectangleTool.descriptor.id)
        m.selectTool(CircleTool.descriptor.id)
        m.selectTool(BrushTool.descriptor.id)
        #expect(m.lastShapeID == CircleTool.descriptor.id)
        #expect(m.currentTool == BrushTool.descriptor.id)
    }

    @Test func preferencesRoundTrip() {
        let m = model()
        m.selectTool(ArrowTool.descriptor.id)
        m.selectWidth(4)
        m.selectColor(StyleColor.presets[3])
        let expected = EditorPreferences(toolID: "arrow", shapeToolID: "arrow", colorHex: "#34C759", customColorHex: nil, widthIndex: 4)
        #expect(m.preferences == expected)
        let restored = model(expected)
        #expect(restored.currentTool == m.currentTool)
        #expect(restored.style.widthIndex == 4)
        #expect(restored.style.color == StyleColor.presets[3])
        #expect(restored.lastShapeID == ArrowTool.descriptor.id)
    }

    @Test func unknownPreferenceToolFallsBack() {
        let m = model(EditorPreferences(toolID: "laser", shapeToolID: "brush", colorHex: "nope", customColorHex: "#ABCDEF", widthIndex: 40))
        #expect(m.currentTool == BrushTool.descriptor.id)
        #expect(m.lastShapeID == RectangleTool.descriptor.id)
        #expect(m.style.color == StyleColor.presets[0])
        #expect(m.customColor?.hex == "#ABCDEF")
        #expect(m.style.widthIndex == 5)
    }
}

@MainActor
@Suite struct EditorMenuTests {
    let registry = try! ToolRegistry([BrushTool(), RectangleTool()])

    @Test func escapeClosesAnOpenMenuFirst() {
        let m = EditorModel(tools: registry, pixelsPerPoint: 1)
        #expect(!m.dismissMenu())
        m.toggle(.width)
        #expect(m.dismissMenu())
        #expect(m.openMenu == nil)
    }

    @Test func chevronClickThatDismissedTheMenuDoesNotReopenIt() {
        var now = Date(timeIntervalSince1970: 100)
        let m = EditorModel(tools: registry, pixelsPerPoint: 1, now: { now })
        m.toggle(.color)
        m.isOpen(.color).wrappedValue = false
        m.toggle(.color)
        #expect(m.openMenu == nil)
        now = now.addingTimeInterval(1)
        m.toggle(.color)
        #expect(m.openMenu == .color)
    }
}
