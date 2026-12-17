import CoreGraphics
import Testing
import ToolAPI
import StandardTools
@testable import Editor

enum LayoutFixture {
    static let registry = try! ToolRegistry([BrushTool(), RectangleTool(), EllipseTool(), TextTool(), RedactTool(), PixelateTool()])
    static let b = ToolbarItem.tool(BrushTool.descriptor.id)
    static let s = ToolbarItem.group(.shapes)
    static let t = ToolbarItem.tool(TextTool.descriptor.id)
    static let h = ToolbarItem.group(.hide)
    static var items: [ToolbarItem] { ToolbarLayout.defaultOrder(registry) }
}

@Suite struct ToolbarLayoutTests {
    let b = LayoutFixture.b
    let s = LayoutFixture.s
    let t = LayoutFixture.t
    let h = LayoutFixture.h

    func layout(order: [String] = [], hidden: [String] = []) -> ToolbarLayout {
        ToolbarLayout(defaultOrder: LayoutFixture.items, storedOrder: order, storedHidden: hidden)
    }

    @Test func defaultsFollowTheRegistry() {
        #expect(layout().visible.filter(\.isTool) == [b, s, t, h])
        #expect(layout().hidden == [])
    }

    @Test func storageIDsRoundTrip() {
        #expect(b.storageID == "tool.brush")
        #expect(h.storageID == "group.hide")
        #expect(ToolbarItem(storageID: "group.shapes") == s)
        #expect(ToolbarItem(storageID: "tool.text") == t)
        #expect(ToolbarItem(storageID: "nope") == nil)
        #expect(ToolbarItem(storageID: "group.nope") == nil)
    }

    @Test func storedOrderWins() {
        #expect(layout(order: ["group.hide", "tool.brush", "group.shapes", "tool.text"]).visible.filter(\.isTool) == [h, b, s, t])
    }

    @Test func unknownIDsAreDroppedAndNewItemsAppended() {
        #expect(layout(order: ["tool.gone", "tool.text", "tool.brush"]).visible.filter(\.isTool) == [t, b, s, h])
    }

    @Test func hiddenStaysHidden() {
        let l = layout(order: ["tool.brush", "group.shapes", "tool.text", "group.hide"], hidden: ["group.shapes"])
        #expect(l.visible.filter(\.isTool) == [b, t, h])
        #expect(l.hidden == [s])
    }

    @Test func hideThenShowReturnsToItsPlace() {
        var l = layout()
        l.hide(b)
        #expect(l.visible.filter(\.isTool) == [s, t, h])
        #expect(l.hidden == [b])
        l.show(b)
        #expect(l.visible == LayoutFixture.items)
        #expect(l.hidden == [])
    }

    @Test func hidingEverythingIsAllowed() {
        var l = layout()
        for item in [b, s, t, h] {
            l.hide(item)
        }
        #expect(l.visible.filter(\.isTool) == [])
        #expect(l.hidden.count == 4)
    }

    @Test func moveReorders() {
        var l = layout()
        l.move(h, toVisibleIndex: 0)
        #expect(l.visible.filter(\.isTool) == [h, b, s, t])
        l.move(h, toVisibleIndex: 3)
        #expect(l.visible.filter(\.isTool) == [b, s, t, h])
    }

    @Test func moveIgnoresHiddenItems() {
        var l = layout()
        l.hide(t)
        l.move(t, toVisibleIndex: 0)
        #expect(l.visible.filter(\.isTool) == [b, s, h])
        #expect(l.hidden == [t])
    }

    @Test func targetIndexClampsToTheEnds() {
        #expect(ToolbarLayout.targetIndex(dragX: -50, otherMids: [20, 60, 100]) == 0)
        #expect(ToolbarLayout.targetIndex(dragX: 70, otherMids: [20, 60, 100]) == 2)
        #expect(ToolbarLayout.targetIndex(dragX: 500, otherMids: [20, 60, 100]) == 3)
    }

    @Test func resetRestoresRegistryOrder() {
        var l = layout()
        l.hide(s)
        l.move(h, toVisibleIndex: 0)
        l.reset(to: LayoutFixture.items)
        #expect(l.visible == LayoutFixture.items)
        #expect(l.hidden == [])
    }

    @Test func storedFormsMatchOrder() {
        var l = layout()
        l.hide(s)
        #expect(Array(l.storedOrder.prefix(3)) == ["tool.brush", "tool.text", "group.hide"])
        #expect(l.storedOrder.last == "group.shapes")
        #expect(l.storedOrder.count == LayoutFixture.items.count)
        #expect(l.storedHidden == ["group.shapes"])
    }

    @Test func defaultOrderEndsWithTheControls() {
        #expect(Array(layout().visible.suffix(12)) == [.control(.selectText), .divider(1), .control(.width), .control(.colour), .control(.pointerColour), .divider(2), .control(.undo), .control(.redo), .space, .control(.share), .control(.save), .control(.copy)])
    }

    @Test func newStorageIDsRoundTrip() {
        for item in [ToolbarItem.control(.pointerColour), .divider(2), .space] {
            #expect(ToolbarItem(storageID: item.storageID) == item)
        }
        #expect(ToolbarItem.control(.copy).storageID == "control.copy")
        #expect(ToolbarItem(storageID: "control.nope") == nil)
        #expect(ToolbarItem(storageID: "divider.3") == nil)
    }

    @Test func aOneZeroLayoutGetsTheControlsInPlace() {
        let l = layout(order: ["group.hide", "tool.brush", "group.shapes", "tool.text"])
        #expect(Array(l.visible.prefix(5)) == [h, b, s, t, .control(.selectText)])
        #expect(l.visible.last == .control(.copy))
    }

    @Test func missingItemsFollowTheirDefaultNeighbour() {
        let l = layout(order: ["control.copy", "tool.brush", "group.shapes", "tool.text", "group.hide", "control.undo"])
        #expect(l.visible.first == .control(.copy))
        #expect(l.visible.firstIndex(of: .control(.redo)) == l.visible.firstIndex(of: .control(.undo))! + 1)
    }

    @Test func controlsHideAndMoveAcrossSections() {
        var l = layout()
        l.hide(.control(.undo))
        l.move(.control(.copy), toVisibleIndex: 0)
        #expect(l.visible.first == .control(.copy))
        #expect(l.hidden == [.control(.undo)])
        l.hide(.divider(1))
        l.hide(.space)
        #expect(l.hidden == [.control(.undo)])
    }

    @Test func sections() {
        #expect(b.section == .tools && ToolbarItem.control(.selectText).section == .tools)
        #expect(ToolbarItem.control(.pointerColour).section == .style)
        #expect(ToolbarItem.control(.redo).section == .history)
        #expect(ToolbarItem.control(.share).section == .output)
        #expect(ToolbarItem.space.section == nil)
    }

    @Test func drawnDropsUselessDividers() {
        let c = ToolbarItem.control(.copy)
        #expect(ToolbarLayout.drawn([.divider(1), b, .divider(1), .divider(2), c, .divider(2)]) == [b, .divider(1), c])
        #expect(ToolbarLayout.drawn([b, .divider(1), .space, c]) == [b, .space, c])
        #expect(ToolbarLayout.drawn([b, .space, .divider(2), c]) == [b, .space, c])
    }
}
