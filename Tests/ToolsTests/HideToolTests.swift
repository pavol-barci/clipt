import Annotation
import CoreGraphics
import Testing
import ToolAPI
@testable import StandardTools

@Suite struct HideToolTests {
    @Test func hideToolsJoinTheHideGroup() throws {
        #expect(RedactTool.descriptor.group == .hide && RedactTool.descriptor.key == "x" && RedactTool.descriptor.note == "Solid block, safe for secrets")
        #expect(PixelateTool.descriptor.group == .hide && PixelateTool.descriptor.key == "p" && PixelateTool.descriptor.note == "Can sometimes be reversed")
        let small = PixelateTool().begin(at: .zero, style: Style(color: .presets[0], widthIndex: 2, pixelsPerPoint: 2), modifiers: [])
        #expect(try #require(small as? Pixelation).blockSize == 18)
        let wide = PixelateTool().begin(at: .zero, style: Style(color: .presets[0], widthIndex: 5, pixelsPerPoint: 2), modifiers: [])
        #expect(try #require(wide as? Pixelation).blockSize == 54)
    }

    @Test func shortHideDragIsDiscarded() {
        let style = Style(color: .presets[0], widthIndex: 2, pixelsPerPoint: 1)
        for tool in [RedactTool() as any Tool, PixelateTool()] {
            let start = tool.begin(at: .zero, style: style, modifiers: [])
            #expect(tool.finish(tool.update(start, to: CGPoint(x: 2, y: 0), modifiers: [])) == nil)
            #expect(tool.finish(tool.update(start, to: CGPoint(x: 20, y: 10), modifiers: [])) != nil)
        }
    }

    @Test func flatHideDragIsDiscarded() {
        let style = Style(color: .presets[0], widthIndex: 2, pixelsPerPoint: 1)
        for tool in [RedactTool() as any Tool, PixelateTool()] {
            let start = tool.begin(at: .zero, style: style, modifiers: [])
            #expect(tool.finish(tool.update(start, to: CGPoint(x: 20, y: 0), modifiers: [])) == nil)
            #expect(tool.finish(tool.update(start, to: CGPoint(x: 20, y: 0), modifiers: [.shift])) != nil)
        }
    }

    @Test func shiftSquaresTheRedaction() throws {
        let tool = RedactTool()
        let a = tool.update(tool.begin(at: .zero, style: Style(color: .presets[0], widthIndex: 2, pixelsPerPoint: 1), modifiers: []), to: CGPoint(x: 40, y: 20), modifiers: [.shift])
        #expect(try #require(a as? Redaction).box.size == CGSize(width: 40, height: 40))
    }
}
