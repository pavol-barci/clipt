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
        let expected = EditorPreferences(toolID: "arrow", shapeToolID: "arrow", colorHex: "#57A773", customColorHex: nil, widthIndex: 4, toolbarOrder: ["tool.brush", "group.shapes", "control.selectText", "divider.1", "control.width", "control.colour", "control.pointerColour", "divider.2", "control.undo", "control.redo", "space", "control.share", "control.save", "control.copy"])
        #expect(m.preferences == expected)
        let restored = model(expected)
        #expect(restored.currentTool == m.currentTool)
        #expect(restored.style.widthIndex == 4)
        #expect(restored.style.color == StyleColor.presets[3])
        #expect(restored.lastShapeID == ArrowTool.descriptor.id)
    }

    @Test func losingFocusClearsThePointerColour() {
        let m = model()
        m.setHoverColor(StyleColor.presets[2])
        m.setOptionHeld(true)
        m.lostFocus(keepSelecting: false)
        #expect(m.hoverColor == nil)
        #expect(!m.isSelectingText)
    }

    @Test func oldBrightPresetMovesToTheNewShade() {
        let m = model(EditorPreferences(toolID: "brush", shapeToolID: "rectangle", colorHex: "#FF3B30", customColorHex: nil, widthIndex: 2))
        #expect(m.style.color == StyleColor.presets[0])
        #expect(m.preferences.colorHex == "#E5534B")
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

@MainActor
@Suite struct EditorTextAndGroupTests {
    let registry = try! ToolRegistry([BrushTool(), RectangleTool(), EllipseTool(), CircleTool(), ArrowTool(), TextTool(), RedactTool(), PixelateTool()])

    func model() -> EditorModel {
        EditorModel(tools: registry, pixelsPerPoint: 1)
    }

    func placedText(_ m: EditorModel) {
        m.selectTool(TextTool.descriptor.id)
        m.placeText(at: CGPoint(x: 5, y: 6))
    }

    @Test func toolbarFollowsRegistryOrder() {
        #expect(model().toolbarItems.filter(\.isTool) == [.tool(BrushTool.descriptor.id), .group(.shapes), .tool(TextTool.descriptor.id), .group(.hide)])
    }

    @Test func hideGroupRemembersItsLastTool() {
        let m = model()
        #expect(m.lastTool(in: .hide)?.id == RedactTool.descriptor.id)
        m.selectTool(PixelateTool.descriptor.id)
        #expect(m.lastTool(in: .hide)?.id == PixelateTool.descriptor.id)
        #expect(m.isCurrent(.hide) && !m.isCurrent(.shapes))
        #expect(m.preferences.hideToolID == "pixelate")
        let restored = EditorModel(tools: registry, pixelsPerPoint: 1, preferences: m.preferences)
        #expect(restored.lastTool(in: .hide)?.id == PixelateTool.descriptor.id)
    }

    @Test func placingTextMakesASizedDraft() {
        let m = model()
        m.selectWidth(3)
        placedText(m)
        #expect(m.textDraft?.origin == CGPoint(x: 5, y: 6))
        #expect(m.textDraft?.size == 26)
        #expect(m.document.items.isEmpty)
        #expect(m.annotationsToDraw.isEmpty)
    }

    @Test func placeTextNeedsTheTextTool() {
        let m = model()
        m.placeText(at: .zero)
        #expect(m.textDraft == nil)
    }

    @Test func committedTextIsAdded() {
        let m = model()
        placedText(m)
        m.commitText("hi\n")
        #expect((m.document.items.last as? TextNote)?.text == "hi")
        #expect(m.textDraft == nil)
    }

    @Test func whitespaceTextAddsNothing() {
        let m = model()
        placedText(m)
        m.commitText("  \n")
        #expect(m.document.items.isEmpty)
        #expect(!m.canUndo)
        #expect(m.textDraft == nil)
    }

    @Test func cancelKeepsEarlierMarks() {
        let m = model()
        m.selectTool(RectangleTool.descriptor.id)
        m.beginDraft(at: .zero, modifiers: [])
        m.endDraft(at: CGPoint(x: 30, y: 30), modifiers: [])
        placedText(m)
        m.cancelText()
        #expect(m.document.items.count == 1)
        #expect(m.textDraft == nil)
    }

    @Test func prepareForOutputCommitsPendingText() {
        let m = model()
        var calls = 0
        m.onCommitPendingText = {
            calls += 1
            m.commitText("x")
        }
        m.prepareForOutput()
        #expect(calls == 0)
        placedText(m)
        m.prepareForOutput()
        #expect(calls == 1)
        #expect(m.document.items.count == 1)
    }
}
