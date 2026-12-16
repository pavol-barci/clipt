import CoreGraphics
import Foundation

public enum ShapeKind: String, Sendable, Codable {
    case rectangle
    case ellipse
    case circle
    case arrow
}

public struct Shape: Annotation, Equatable {
    public let id: UUID
    public var kind: ShapeKind
    public var start: CGPoint
    public var end: CGPoint
    public var constrained: Bool
    public var color: StyleColor
    public var width: CGFloat
    public var pixelsPerPoint: CGFloat

    public init(id: UUID = UUID(), kind: ShapeKind, start: CGPoint, end: CGPoint, constrained: Bool, color: StyleColor, width: CGFloat, pixelsPerPoint: CGFloat) {
        self.id = id
        self.kind = kind
        self.start = start
        self.end = end
        self.constrained = constrained
        self.color = color
        self.width = width
        self.pixelsPerPoint = pixelsPerPoint
    }

    public var minimumHead: CGFloat { 14 * pixelsPerPoint }
    public var minimumDrag: CGFloat { 3 * pixelsPerPoint }

    public var box: CGRect {
        ShapeGeometry.box(from: start, to: end, square: constrained || kind == .circle)
    }

    public var arrowTip: CGPoint {
        constrained ? ShapeGeometry.snap45(from: start, to: end) : end
    }

    public var bounds: CGRect {
        switch kind {
        case .arrow:
            let tip = arrowTip
            let head = max(minimumHead, width * 3.4)
            return CGRect(x: min(start.x, tip.x), y: min(start.y, tip.y), width: abs(tip.x - start.x), height: abs(tip.y - start.y)).insetBy(dx: -head, dy: -head)
        case .rectangle, .ellipse, .circle:
            return box.insetBy(dx: -width, dy: -width)
        }
    }

    public func draw(in context: CGContext, source: CGImage) {
        context.saveGState()
        defer { context.restoreGState() }
        context.setStrokeColor(color.cgColor)
        context.setFillColor(color.cgColor)
        context.setLineWidth(width)
        context.setLineCap(.round)
        context.setLineJoin(.round)
        switch kind {
        case .rectangle:
            let rect = box
            let radius = min(width * 0.6, rect.width / 2, rect.height / 2)
            context.addPath(CGPath(roundedRect: rect, cornerWidth: radius, cornerHeight: radius, transform: nil))
            context.strokePath()
        case .ellipse, .circle:
            let rect = box
            let center = CGPoint(x: rect.midX, y: rect.midY)
            let rx = max(rect.width / 2, 0.5)
            let ry = max(rect.height / 2, 0.5)
            context.addEllipse(in: CGRect(x: center.x - rx, y: center.y - ry, width: rx * 2, height: ry * 2))
            context.strokePath()
        case .arrow:
            guard let parts = ShapeGeometry.arrow(from: start, to: arrowTip, width: width, minimumHead: minimumHead) else { return }
            context.move(to: start)
            context.addLine(to: parts.shaftEnd)
            context.strokePath()
            context.move(to: parts.tip)
            context.addLine(to: parts.left)
            context.addLine(to: parts.right)
            context.closePath()
            context.setLineWidth(max(1, width * 0.4))
            context.drawPath(using: .fillStroke)
        }
    }
}
