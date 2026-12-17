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
    static var items: [ToolbarItem] { ToolbarLayout.registryItems(registry) }
}

@Suite struct ToolbarLayoutTests {
    let b = LayoutFixture.b
    let s = LayoutFixture.s
    let t = LayoutFixture.t
    let h = LayoutFixture.h

    func layout(order: [String] = [], hidden: [String] = []) -> ToolbarLayout {
        ToolbarLayout(registryItems: LayoutFixture.items, storedOrder: order, storedHidden: hidden)
    }

    @Test func defaultsFollowTheRegistry() {
        #expect(layout().visible == [b, s, t, h])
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
        #expect(layout(order: ["group.hide", "tool.brush", "group.shapes", "tool.text"]).visible == [h, b, s, t])
    }

    @Test func unknownIDsAreDroppedAndNewItemsAppended() {
        #expect(layout(order: ["tool.gone", "tool.text", "tool.brush"]).visible == [t, b, s, h])
    }

    @Test func hiddenStaysHidden() {
        let l = layout(order: ["tool.brush", "group.shapes", "tool.text", "group.hide"], hidden: ["group.shapes"])
        #expect(l.visible == [b, t, h])
        #expect(l.hidden == [s])
    }

    @Test func hideThenShowAppends() {
        var l = layout()
        l.hide(b)
        #expect(l.visible == [s, t, h])
        #expect(l.hidden == [b])
        l.show(b)
        #expect(l.visible == [s, t, h, b])
        #expect(l.hidden == [])
    }

    @Test func hidingEverythingIsAllowed() {
        var l = layout()
        for item in [b, s, t, h] {
            l.hide(item)
        }
        #expect(l.visible == [])
        #expect(l.hidden.count == 4)
    }

    @Test func moveReorders() {
        var l = layout()
        l.move(h, toVisibleIndex: 0)
        #expect(l.visible == [h, b, s, t])
        l.move(h, toVisibleIndex: 9)
        #expect(l.visible == [b, s, t, h])
    }

    @Test func moveIgnoresHiddenItems() {
        var l = layout()
        l.hide(t)
        l.move(t, toVisibleIndex: 0)
        #expect(l.visible == [b, s, h])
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
        #expect(l.visible == [b, s, t, h])
        #expect(l.hidden == [])
    }

    @Test func storedFormsMatchOrder() {
        var l = layout()
        l.hide(s)
        #expect(l.storedOrder == ["tool.brush", "tool.text", "group.hide", "group.shapes"])
        #expect(l.storedHidden == ["group.shapes"])
    }
}
