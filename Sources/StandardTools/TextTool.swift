import Annotation
import CoreGraphics
import ToolAPI

public struct TextTool: Tool {
    public static let descriptor = ToolDescriptor(id: ToolID(rawValue: "text"), name: "Text", symbol: "textformat", key: "t", summary: "Click and type. Enter keeps it, Shift+Enter adds a line.")

    public init() {}

    public var interaction: ToolInteraction { .placeText }

    public func begin(at point: CGPoint, style: Style, modifiers: ToolModifiers) -> any Annotation {
        TextNote(text: "", origin: point, size: Style.textSizes[style.clampedWidthIndex] * style.pixelsPerPoint, color: style.color)
    }

    public func update(_ annotation: any Annotation, to point: CGPoint, modifiers: ToolModifiers) -> any Annotation {
        annotation
    }

    public func finish(_ annotation: any Annotation) -> (any Annotation)? {
        guard var note = annotation as? TextNote, !note.isBlank else { return nil }
        while note.text.hasSuffix("\n") {
            note.text.removeLast()
        }
        return note
    }
}
