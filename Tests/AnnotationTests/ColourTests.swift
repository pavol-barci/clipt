import CoreGraphics
import Testing
@testable import Annotation

@Suite struct ColourTests {
    @Test func hexRoundTrips() {
        #expect(StyleColor.presets[0].hex == "#E5534B")
        #expect(StyleColor.presets.map(\.hex) == ["#E5534B", "#EC8A3A", "#E8C547", "#57A773", "#4A90E2", "#9B72CF", "#F5F5F7", "#1D1D1F"])
        #expect(StyleColor(hex: "4a90e2") == StyleColor.presets[4])
        #expect(StyleColor(hex: "#E8C547") == StyleColor.presets[2])
        #expect(StyleColor(hex: "#12345") == nil && StyleColor(hex: "zzzzzz") == nil)
        #expect(StyleColor(hex: "#1234567") == nil && StyleColor(hex: "") == nil)
    }

    @Test func hexClampsOutOfRangeComponents() {
        #expect(StyleColor(red: 1.2, green: -0.1, blue: 0.5).hex == "#FF0080")
    }

    @Test func samplesPixelFromTopLeft() {
        let image = TestImages.twoTone(width: 40, height: 20)
        #expect(PixelSampler.color(in: image, atPixel: CGPoint(x: 2, y: 15))?.hex == "#FFCC00")
        #expect(PixelSampler.color(in: image, atPixel: CGPoint(x: 30, y: 2))?.blue == 1)
        #expect(PixelSampler.color(in: image, atPixel: CGPoint(x: 40, y: 0)) == nil)
        #expect(PixelSampler.color(in: image, atPixel: CGPoint(x: -1, y: 0)) == nil)
    }

    @Test func samplesExactPreset() {
        let blue = StyleColor.presets[4]
        let image = TestImages.solid(width: 8, height: 8, rgb: (CGFloat(blue.red), CGFloat(blue.green), CGFloat(blue.blue)))
        #expect(PixelSampler.color(in: image, atPixel: CGPoint(x: 3, y: 3))?.hex == "#4A90E2")
    }

    @Test func samplesSRGBFromP3Image() throws {
        let p3 = CGColorSpace(name: CGColorSpace.displayP3)!
        let context = try #require(CGContext(data: nil, width: 8, height: 8, bitsPerComponent: 8, bytesPerRow: 0, space: p3, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue))
        context.setFillColor(StyleColor.presets[0].cgColor)
        context.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        let image = try #require(context.makeImage())
        let sampled = try #require(PixelSampler.color(in: image, atPixel: CGPoint(x: 4, y: 4)))
        #expect(abs(sampled.red * 255 - 229) <= 1)
        #expect(abs(sampled.green * 255 - 83) <= 1)
        #expect(abs(sampled.blue * 255 - 75) <= 1)
    }
}
