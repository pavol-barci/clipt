import AppKit

enum LogoMark {
    static let strokes: [[CGPoint]] = [
        [CGPoint(x: 18, y: 27), CGPoint(x: 18, y: 18), CGPoint(x: 27, y: 18)],
        [CGPoint(x: 37, y: 18), CGPoint(x: 46, y: 18), CGPoint(x: 46, y: 27)],
        [CGPoint(x: 46, y: 37), CGPoint(x: 46, y: 46), CGPoint(x: 37, y: 46)],
        [CGPoint(x: 27, y: 46), CGPoint(x: 18, y: 46), CGPoint(x: 18, y: 37)],
    ]
    static let gridMin: CGFloat = 18
    static let gridSpan: CGFloat = 28

    static func path(in rect: CGRect, flipped: Bool) -> CGPath {
        let path = CGMutablePath()
        for stroke in strokes {
            let points = stroke.map { point in
                let x = rect.minX + (point.x - gridMin) / gridSpan * rect.width
                let unit = (point.y - gridMin) / gridSpan * rect.height
                return CGPoint(x: x, y: flipped ? rect.minY + unit : rect.maxY - unit)
            }
            path.addLines(between: points)
        }
        return path
    }

    static func menuBarImage() -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: false) { bounds in
            guard let context = NSGraphicsContext.current?.cgContext else { return false }
            context.addPath(path(in: bounds.insetBy(dx: 2, dy: 2), flipped: false))
            context.setStrokeColor(NSColor.black.cgColor)
            context.setLineWidth(1.6)
            context.setLineCap(.round)
            context.setLineJoin(.round)
            context.strokePath()
            return true
        }
        image.isTemplate = true
        image.accessibilityDescription = "Clipt"
        return image
    }
}
