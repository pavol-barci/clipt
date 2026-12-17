import Annotation
import CoreGraphics
import ToolAPI

public struct RedactTool: Tool {
    public static let descriptor = ToolDescriptor(id: ToolID(rawValue: "redact"), name: "Redact", symbol: "rectangle.inset.filled", key: "x", group: .hide, note: "Solid block, safe for secrets", summary: "Covers an area with solid black. Safe for secrets.")

    public init() {}

    public var interaction: ToolInteraction { .drag }

    public func begin(at point: CGPoint, style: Style, modifiers: ToolModifiers) -> any Annotation {
        Redaction(start: point, end: point, constrained: modifiers.contains(.shift), pixelsPerPoint: style.pixelsPerPoint)
    }

    public func update(_ annotation: any Annotation, to point: CGPoint, modifiers: ToolModifiers) -> any Annotation {
        guard var redaction = annotation as? Redaction else { return annotation }
        redaction.end = point
        redaction.constrained = modifiers.contains(.shift)
        return redaction
    }

    public func finish(_ annotation: any Annotation) -> (any Annotation)? {
        guard let redaction = annotation as? Redaction,
              hypot(redaction.end.x - redaction.start.x, redaction.end.y - redaction.start.y) >= redaction.minimumDrag,
              redaction.box.width >= 1, redaction.box.height >= 1 else { return nil }
        return redaction
    }
}

public struct PixelateTool: Tool {
    public static let descriptor = ToolDescriptor(id: ToolID(rawValue: "pixelate"), name: "Pixelate", symbol: "checkerboard.rectangle", key: "p", group: .hide, note: "Can sometimes be reversed", summary: "Blocks from the original screenshot. Can sometimes be reversed.")

    public init() {}

    public var interaction: ToolInteraction { .drag }

    public func begin(at point: CGPoint, style: Style, modifiers: ToolModifiers) -> any Annotation {
        let block = max(9 * style.pixelsPerPoint, style.lineWidth * 1.5)
        return Pixelation(start: point, end: point, constrained: modifiers.contains(.shift), blockSize: block, pixelsPerPoint: style.pixelsPerPoint)
    }

    public func update(_ annotation: any Annotation, to point: CGPoint, modifiers: ToolModifiers) -> any Annotation {
        guard var pixelation = annotation as? Pixelation else { return annotation }
        pixelation.end = point
        pixelation.constrained = modifiers.contains(.shift)
        return pixelation
    }

    public func finish(_ annotation: any Annotation) -> (any Annotation)? {
        guard let pixelation = annotation as? Pixelation,
              hypot(pixelation.end.x - pixelation.start.x, pixelation.end.y - pixelation.start.y) >= pixelation.minimumDrag,
              pixelation.box.width >= 1, pixelation.box.height >= 1 else { return nil }
        return pixelation
    }
}
