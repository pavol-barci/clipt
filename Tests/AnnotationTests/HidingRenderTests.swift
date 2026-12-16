import CoreGraphics
import Testing
@testable import Annotation

@Suite struct HidingRenderTests {
    let source = TestImages.twoTone(width: 40, height: 20)

    func pixelation(_ start: CGPoint, _ end: CGPoint, block: CGFloat = 10) -> Pixelation {
        Pixelation(start: start, end: end, constrained: false, blockSize: block, pixelsPerPoint: 1)
    }

    @Test func redactionIsSolidBlack() throws {
        let out = try #require(Renderer.flatten(source, annotations: [Redaction(start: CGPoint(x: 5, y: 5), end: CGPoint(x: 30, y: 15), constrained: false, pixelsPerPoint: 1)]))
        #expect(TestImages.rgb(out, x: 6, y: 6) == [0, 0, 0])
        #expect(TestImages.rgb(out, x: 29, y: 14) == [0, 0, 0])
        #expect(TestImages.rgb(out, x: 35, y: 18) == TestImages.rgb(source, x: 35, y: 18))
    }

    @Test func pixelationBlocksAreUniform() throws {
        let out = try #require(Renderer.flatten(source, annotations: [pixelation(.zero, CGPoint(x: 40, y: 20))]))
        for cx in stride(from: 0, to: 40, by: 10) {
            for cy in stride(from: 0, to: 20, by: 10) {
                #expect(TestImages.rgb(out, x: cx + 1, y: cy + 1) == TestImages.rgb(out, x: cx + 8, y: cy + 8))
            }
        }
        #expect(TestImages.rgb(out, x: 0, y: 10)[0] > 200)
        #expect(TestImages.rgb(out, x: 30, y: 0)[2] > 200)
    }

    @Test func pixelationIgnoresEarlierMarks() throws {
        let stroke = Stroke(points: [CGPoint(x: 0, y: 5), CGPoint(x: 40, y: 5)], color: .presets[0], width: 4)
        let out = try #require(Renderer.flatten(source, annotations: [stroke, pixelation(.zero, CGPoint(x: 40, y: 20))]))
        #expect(TestImages.rgb(out, x: 20, y: 5)[1] > 100)
    }

    @Test func pixelationClipsToTheImage() throws {
        let out = try #require(Renderer.flatten(source, annotations: [pixelation(CGPoint(x: 30, y: 10), CGPoint(x: 60, y: 40))]))
        #expect(out.width == 40 && out.height == 20)
        #expect(TestImages.rgb(out, x: 35, y: 15) == TestImages.rgb(out, x: 38, y: 18))
    }

    @Test func tinyPixelationIsOneBlock() throws {
        let out = try #require(Renderer.flatten(source, annotations: [pixelation(CGPoint(x: 2, y: 2), CGPoint(x: 6, y: 6))]))
        #expect(TestImages.rgb(out, x: 2, y: 2) == TestImages.rgb(out, x: 5, y: 5))
    }

    @Test func pixelationNeverUncoversARedaction() throws {
        let redaction = Redaction(start: CGPoint(x: 5, y: 5), end: CGPoint(x: 30, y: 15), constrained: false, pixelsPerPoint: 1)
        let out = try #require(Renderer.flatten(source, annotations: [redaction, pixelation(.zero, CGPoint(x: 40, y: 20))]))
        #expect(TestImages.rgb(out, x: 10, y: 10) == [0, 0, 0])
        #expect(TestImages.rgb(out, x: 29, y: 14) == [0, 0, 0])
    }
}
