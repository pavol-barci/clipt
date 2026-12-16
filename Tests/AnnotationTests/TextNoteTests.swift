import CoreGraphics
import CoreText
import Foundation
import Testing
@testable import Annotation

@Suite struct TextNoteTests {
    @Test func textLandsInsideItsBounds() throws {
        let note = TextNote(text: "Hi", origin: CGPoint(x: 10, y: 10), size: 20, color: .presets[0])
        let out = try #require(Renderer.flatten(TestImages.solid(width: 100, height: 50), annotations: [note]))
        let pixels = TestImages.rgba(out)
        var redInside = false
        for y in 0..<50 {
            for x in 0..<100 {
                let o = (y * 100 + x) * 4
                let (r, g, b) = (pixels[o], pixels[o + 1], pixels[o + 2])
                if x < 9 || y < 9 {
                    #expect(r == 255 && g == 255 && b == 255, "pixel \(x),\(y)")
                }
                if note.bounds.contains(CGPoint(x: Double(x) + 0.5, y: Double(y) + 0.5)), r > 200, g < 120 {
                    redInside = true
                }
            }
        }
        #expect(redInside)
    }

    @Test func linesStackByLineHeight() {
        let one = TextNote(text: "a", origin: .zero, size: 20, color: .presets[0])
        let two = TextNote(text: "a\nb", origin: .zero, size: 20, color: .presets[0])
        #expect(one.lineHeight > 20)
        #expect(one.bounds.height == one.lineHeight)
        #expect(two.bounds.height == 2 * one.lineHeight)
        #expect(TextNote(text: "a\n\nb", origin: .zero, size: 20, color: .presets[0]).lines == ["a", "", "b"])
    }

    @Test func blankTextIsBlank() {
        #expect(TextNote(text: "  \n ", origin: .zero, size: 20, color: .presets[0]).isBlank)
        #expect(!TextNote(text: "x", origin: .zero, size: 20, color: .presets[0]).isBlank)
    }

    @Test func fontIsSemibold() throws {
        let traits = CTFontCopyTraits(TextNote.font(size: 20)) as NSDictionary
        let weight = try #require(traits[kCTFontWeightTrait] as? Double)
        #expect(weight > 0.2 && weight < 0.5)
    }
}
