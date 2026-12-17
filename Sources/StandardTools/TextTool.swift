import Annotation
import CoreGraphics
import Foundation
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

    static func tidy(_ text: String) -> String {
        var normalised = text.replacingOccurrences(of: "\r\n", with: "\n")
        for separator in ["\r", "\u{2028}", "\u{2029}"] {
            normalised = normalised.replacingOccurrences(of: separator, with: "\n")
        }
        var lines = normalised.components(separatedBy: "\n")
        while lines.count > 1, let last = lines.last, last.trimmingCharacters(in: .whitespaces).isEmpty {
            lines.removeLast()
        }
        return lines.joined(separator: "\n")
    }

    public func finish(_ annotation: any Annotation) -> (any Annotation)? {
        guard var note = annotation as? TextNote, !note.isBlank else { return nil }
        note.text = Self.tidy(note.text)
        return note
    }
}
