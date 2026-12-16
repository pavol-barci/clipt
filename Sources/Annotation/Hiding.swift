import CoreGraphics
import Foundation

public struct Redaction: Annotation, Equatable {
    public let id: UUID
    public var start: CGPoint
    public var end: CGPoint
    public var constrained: Bool
    public var pixelsPerPoint: CGFloat

    public init(id: UUID = UUID(), start: CGPoint, end: CGPoint, constrained: Bool, pixelsPerPoint: CGFloat) {
        self.id = id
        self.start = start
        self.end = end
        self.constrained = constrained
        self.pixelsPerPoint = pixelsPerPoint
    }

    public var box: CGRect { ShapeGeometry.box(from: start, to: end, square: constrained) }
    public var bounds: CGRect { box }
    public var minimumDrag: CGFloat { 3 * pixelsPerPoint }

    public func draw(in context: CGContext, source: CGImage) {
        context.saveGState()
        defer { context.restoreGState() }
        context.setFillColor(CGColor(srgbRed: 0, green: 0, blue: 0, alpha: 1))
        context.fill(box)
    }
}

public struct Pixelation: Annotation, Equatable {
    public let id: UUID
    public var start: CGPoint
    public var end: CGPoint
    public var constrained: Bool
    public var blockSize: CGFloat
    public var pixelsPerPoint: CGFloat

    public init(id: UUID = UUID(), start: CGPoint, end: CGPoint, constrained: Bool, blockSize: CGFloat, pixelsPerPoint: CGFloat) {
        self.id = id
        self.start = start
        self.end = end
        self.constrained = constrained
        self.blockSize = blockSize
        self.pixelsPerPoint = pixelsPerPoint
    }

    public var box: CGRect { ShapeGeometry.box(from: start, to: end, square: constrained) }
    public var bounds: CGRect { box }
    public var minimumDrag: CGFloat { 3 * pixelsPerPoint }

    public func draw(in context: CGContext, source: CGImage) {
        let area = box.intersection(CGRect(x: 0, y: 0, width: source.width, height: source.height)).integral
        guard !area.isNull, area.width >= 1, area.height >= 1, blockSize > 0 else { return }
        guard let crop = source.cropping(to: area) else { return }
        let columns = max(1, Int((area.width / blockSize).rounded(.up)))
        let rows = max(1, Int((area.height / blockSize).rounded(.up)))
        let space = CGColorSpace(name: CGColorSpace.sRGB)!
        var pixels = [UInt8](repeating: 0, count: columns * rows * 4)
        let drawn: Bool = pixels.withUnsafeMutableBytes { buffer in
            guard let small = CGContext(data: buffer.baseAddress, width: columns, height: rows, bitsPerComponent: 8, bytesPerRow: columns * 4, space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            small.interpolationQuality = .medium
            small.draw(crop, in: CGRect(x: 0, y: 0, width: columns, height: rows))
            return true
        }
        guard drawn else { return }
        context.saveGState()
        defer { context.restoreGState() }
        context.setShouldAntialias(false)
        for row in 0..<rows {
            for column in 0..<columns {
                let offset = (row * columns + column) * 4
                let cell = CGRect(x: area.minX + CGFloat(column) * blockSize, y: area.minY + CGFloat(row) * blockSize, width: blockSize, height: blockSize).intersection(area)
                guard !cell.isNull else { continue }
                context.setFillColor(CGColor(srgbRed: CGFloat(pixels[offset]) / 255, green: CGFloat(pixels[offset + 1]) / 255, blue: CGFloat(pixels[offset + 2]) / 255, alpha: 1))
                context.fill(cell)
            }
        }
    }
}
