import CoreGraphics
import Foundation

public struct ArrowParts: Equatable, Sendable {
    public let shaftEnd: CGPoint
    public let tip: CGPoint
    public let left: CGPoint
    public let right: CGPoint
    public let headLength: CGFloat
}

public enum ShapeGeometry {
    public static func box(from start: CGPoint, to end: CGPoint, square: Bool) -> CGRect {
        var width = end.x - start.x
        var height = end.y - start.y
        if square {
            let side = max(abs(width), abs(height))
            width = width < 0 ? -side : side
            height = height < 0 ? -side : side
        }
        return CGRect(x: min(start.x, start.x + width), y: min(start.y, start.y + height), width: abs(width), height: abs(height))
    }

    public static func snap45(from start: CGPoint, to end: CGPoint) -> CGPoint {
        let dx = end.x - start.x
        let dy = end.y - start.y
        let length = hypot(dx, dy)
        guard length > 0 else { return end }
        let step = CGFloat.pi / 4
        let angle = (atan2(dy, dx) / step).rounded() * step
        return CGPoint(x: start.x + cos(angle) * length, y: start.y + sin(angle) * length)
    }

    public static func arrow(from start: CGPoint, to tip: CGPoint, width: CGFloat, minimumHead: CGFloat) -> ArrowParts? {
        let dx = tip.x - start.x
        let dy = tip.y - start.y
        let length = hypot(dx, dy)
        guard length >= 1 else { return nil }
        let ux = dx / length
        let uy = dy / length
        let head = min(length, max(minimumHead, width * 3.4))
        let half = head * 0.55
        let baseX = tip.x - ux * head
        let baseY = tip.y - uy * head
        return ArrowParts(
            shaftEnd: CGPoint(x: tip.x - ux * head * 0.7, y: tip.y - uy * head * 0.7),
            tip: tip,
            left: CGPoint(x: baseX - uy * half, y: baseY + ux * half),
            right: CGPoint(x: baseX + uy * half, y: baseY - ux * half),
            headLength: head
        )
    }
}
