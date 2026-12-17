import Annotation
import CoreGraphics
import Testing
import ToolAPI
@testable import StandardTools

@Suite struct TextToolTests {
    @Test func textToolPlacesASizedNote() throws {
        let tool = TextTool()
        let style = Style(color: .presets[4], widthIndex: 2, pixelsPerPoint: 2)
        let note = try #require(tool.begin(at: CGPoint(x: 3, y: 4), style: style, modifiers: []) as? TextNote)
        #expect(note.origin == CGPoint(x: 3, y: 4) && note.size == 40 && note.text.isEmpty && note.color == .presets[4])
        #expect(tool.finish(note) == nil)
        var typed = note
        typed.text = "hi\n\n"
        #expect((tool.finish(typed) as? TextNote)?.text == "hi")
        #expect(TextTool.descriptor.key == "t" && TextTool.descriptor.group == nil)
        #expect(tool.interaction == .placeText)
    }

    @Test func finishTidiesLineBreaks() throws {
        let tool = TextTool()
        var note = try #require(tool.begin(at: .zero, style: Style(color: .presets[0], widthIndex: 2, pixelsPerPoint: 1), modifiers: []) as? TextNote)
        note.text = "a\r\nb\rc\u{2028}d\u{2029}e"
        #expect((tool.finish(note) as? TextNote)?.text == "a\nb\nc\nd\ne")
        note.text = "hi  there\n  \n\t\n"
        #expect((tool.finish(note) as? TextNote)?.text == "hi  there")
        note.text = "\nhi"
        #expect((tool.finish(note) as? TextNote)?.text == "\nhi")
    }
}
