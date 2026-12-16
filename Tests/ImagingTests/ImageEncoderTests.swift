import CoreGraphics
import Foundation
import ImageIO
import Testing
@testable import Imaging

@Suite struct ImageEncoderTests {
    @Test func pngHasSignatureAndSize() throws {
        let data = try #require(ImageEncoder.png(TestImages.solid(width: 12, height: 7)))
        #expect(data.prefix(4) == Data([0x89, 0x50, 0x4E, 0x47]))
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let decoded = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(decoded.width == 12)
        #expect(decoded.height == 7)
    }
}
