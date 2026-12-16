import Testing
import ToolAPI
@testable import StandardTools

@Suite struct ToolSummaryTests {
    @Test func everyStandardToolExplainsItself() {
        let descriptors = [BrushTool.descriptor, RectangleTool.descriptor, EllipseTool.descriptor, CircleTool.descriptor, ArrowTool.descriptor, TextTool.descriptor, RedactTool.descriptor, PixelateTool.descriptor]
        for descriptor in descriptors {
            #expect(!(descriptor.summary ?? "").isEmpty, "\(descriptor.name) has no summary")
        }
        #expect(BrushTool.descriptor.summary == "Draw freehand. A click leaves a dot.")
        #expect(PixelateTool.descriptor.summary == "Blocks from the original screenshot. Can sometimes be reversed.")
    }
}
