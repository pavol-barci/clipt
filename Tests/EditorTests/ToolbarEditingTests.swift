import CliptCore
import CoreGraphics
import Foundation
import Testing
import ToolAPI
import StandardTools
@testable import Editor

@MainActor
final class EditingRecorder {
    var commits = 0
    var scheduled: [String] = []
}

@MainActor
@Suite struct ToolbarEditingTests {
    let b = LayoutFixture.b
    let s = LayoutFixture.s
    let t = LayoutFixture.t
    let h = LayoutFixture.h

    func model(_ preferences: EditorPreferences = .defaults) -> EditorModel {
        EditorModel(tools: LayoutFixture.registry, pixelsPerPoint: 1, preferences: preferences)
    }

    func preferences(order: [String], hidden: [String]) -> EditorPreferences {
        var p = EditorPreferences.defaults
        p.toolbarOrder = order
        p.toolbarHidden = hidden
        return p
    }

    @Test func layoutComesFromPreferences() {
        let m = model(preferences(order: ["group.hide", "tool.brush", "group.shapes", "tool.text"], hidden: ["group.shapes"]))
        #expect(m.toolbarItems.filter(\.isTool) == [h, b, t])
        #expect(m.hiddenItems == [s])
    }

    @Test func preferencesCarryTheLayout() {
        let m = model()
        m.hideItem(t)
        m.itemMids = [b: 40, s: 80, h: 160]
        m.dragItem(h, toX: 0)
        #expect(Array(m.preferences.toolbarOrder.prefix(3)) == ["group.hide", "tool.brush", "group.shapes"])
        #expect(m.preferences.toolbarOrder.last == "tool.text")
        #expect(m.preferences.toolbarHidden == ["tool.text"])
        #expect(model(m.preferences).toolbarItems == m.toolbarItems)
    }

    @Test func overflowListsHiddenTools() {
        let m = model()
        m.hideItem(s)
        m.hideItem(b)
        #expect(m.overflowEntries == [.section(.tools), .tool(BrushTool.descriptor.id), .groupHeader(.shapes), .tool(RectangleTool.descriptor.id), .tool(EllipseTool.descriptor.id)])
    }

    @Test func overflowGroupsBySection() {
        let m = model(preferences(order: [], hidden: ["control.copy", "tool.text", "control.undo", "control.width"]))
        #expect(m.overflowEntries == [.section(.tools), .tool(TextTool.descriptor.id), .section(.style), .control(.width), .section(.history), .control(.undo), .section(.output), .control(.copy)])
    }

    @Test func hidingTheCurrentToolTintsTheOverflow() {
        let m = model()
        m.selectTool(RectangleTool.descriptor.id)
        m.hideItem(s)
        #expect(m.isCurrentHidden)
        #expect(m.currentTool == RectangleTool.descriptor.id)
        m.showItem(s)
        #expect(!m.isCurrentHidden)
    }

    @Test func hiddenToolCanStillBeSelected() {
        let m = model()
        m.selectTool(TextTool.descriptor.id)
        m.hideItem(b)
        m.selectTool(BrushTool.descriptor.id)
        #expect(m.currentTool == BrushTool.descriptor.id)
        #expect(m.isCurrentHidden)
    }

    @Test func beginEditingClosesMenusAndCommitsText() {
        let m = model()
        let recorder = EditingRecorder()
        m.onCommitPendingText = { recorder.commits += 1 }
        m.hoverBegan(.undo)
        m.tipDue("undo")
        m.openMenu = .width
        m.beginEditingToolbar()
        #expect(m.openMenu == nil)
        #expect(m.tip == nil)
        #expect(recorder.commits == 1)
        #expect(m.isEditingToolbar)
    }

    @Test func editingBlocksDrawingAndTips() {
        let m = model()
        let recorder = EditingRecorder()
        m.scheduleTip = { recorder.scheduled.append($0) }
        m.beginEditingToolbar()
        m.beginDraft(at: .zero, modifiers: [])
        #expect(m.draft == nil)
        m.hoverBegan(.undo)
        #expect(m.hovered == nil)
        #expect(recorder.scheduled == [])
    }

    @Test func endEditingClearsTheDrag() {
        let m = model()
        m.beginEditingToolbar()
        m.dragItem(b, toX: 500)
        #expect(m.draggingItem == b)
        m.endEditingToolbar()
        #expect(m.draggingItem == nil)
        #expect(!m.isEditingToolbar)
    }

    @Test func anyControlCanBeHiddenAndShown() {
        let m = model()
        m.beginEditingToolbar()
        m.hideItem(.control(.save))
        #expect(m.hiddenItems == [.control(.save)])
        m.hideItem(.divider(2))
        #expect(m.hiddenItems == [.control(.save)])
        m.showItem(.control(.save))
        #expect(m.hiddenItems.isEmpty)
        #expect(m.toolbarItems.contains(.control(.save)))
    }

    @Test func resetRestores() {
        let m = model()
        m.hideItem(s)
        m.itemMids = [b: 40, t: 120, h: 160]
        m.dragItem(h, toX: 0)
        m.resetToolbar()
        #expect(m.toolbarItems == LayoutFixture.items)
        #expect(m.hiddenItems == [])
    }

    @Test func toolbarCopyWaitsBrieflyAfterDone() {
        let clock = TestClock()
        let m = EditorModel(tools: LayoutFixture.registry, pixelsPerPoint: 1, now: { MainActor.assumeIsolated { clock.now } })
        #expect(m.acceptsToolbarCopy)
        m.beginEditingToolbar()
        m.endEditingToolbar()
        #expect(!m.acceptsToolbarCopy)
        clock.now += 0.5
        #expect(m.acceptsToolbarCopy)
    }
}
