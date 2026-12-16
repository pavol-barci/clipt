import CoreGraphics

public enum SelectionGeometry {
    public static let minimumSide: CGFloat = 4

    public static func rect(from start: CGPoint, to end: CGPoint, in bounds: CGRect) -> CGRect {
        let raw = CGRect(x: min(start.x, end.x), y: min(start.y, end.y), width: abs(end.x - start.x), height: abs(end.y - start.y))
        let clamped = raw.intersection(bounds)
        return clamped.isNull ? .zero : clamped
    }

    public static func isUsable(_ rect: CGRect) -> Bool {
        rect.width >= minimumSide && rect.height >= minimumSide
    }

    public static func sizeLabel(_ rect: CGRect) -> String {
        "\(Int(rect.width.rounded())) × \(Int(rect.height.rounded()))"
    }

    public static func pillOrigin(selection: CGRect, pillSize: CGSize, in bounds: CGRect) -> CGPoint {
        let x = max(selection.maxX - pillSize.width, bounds.minX + 4)
        var y = selection.minY - 8 - pillSize.height
        if y < bounds.minY + 4 {
            y = selection.minY + 6
        }
        return CGPoint(x: x, y: y)
    }
}
