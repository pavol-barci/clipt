import CoreGraphics
import CoreText
import Foundation

public struct TextNote: Annotation, Equatable {
    public static let weight: CGFloat = 0.3

    public let id: UUID
    public var text: String
    public var origin: CGPoint
    public var size: CGFloat
    public var color: StyleColor

    public init(id: UUID = UUID(), text: String, origin: CGPoint, size: CGFloat, color: StyleColor) {
        self.id = id
        self.text = text
        self.origin = origin
        self.size = size
        self.color = color
    }

    public static func font(size: CGFloat) -> CTFont {
        let base = CTFontCreateUIFontForLanguage(.system, size, nil) ?? CTFontCreateWithName("Helvetica" as CFString, size, nil)
        let traits = [kCTFontWeightTrait: weight] as CFDictionary
        let descriptor = CTFontDescriptorCreateCopyWithAttributes(CTFontCopyFontDescriptor(base), [kCTFontTraitsAttribute: traits] as CFDictionary)
        return CTFontCreateWithFontDescriptor(descriptor, size, nil)
    }

    public var lineHeight: CGFloat {
        let font = Self.font(size: size)
        return CTFontGetAscent(font) + CTFontGetDescent(font) + CTFontGetLeading(font)
    }

    public var lines: [String] {
        text.components(separatedBy: "\n")
    }

    public var isBlank: Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    public var bounds: CGRect {
        let font = Self.font(size: size)
        let width = lines.map { line in
            CGFloat(CTLineGetTypographicBounds(makeLine(line, font: font), nil, nil, nil))
        }.max() ?? 0
        return CGRect(x: origin.x, y: origin.y, width: width, height: CGFloat(lines.count) * lineHeight)
    }

    public func draw(in context: CGContext, source: CGImage) {
        let font = Self.font(size: size)
        let ascent = CTFontGetAscent(font)
        let height = lineHeight
        context.saveGState()
        defer { context.restoreGState() }
        context.textMatrix = CGAffineTransform(scaleX: 1, y: -1)
        for (index, line) in lines.enumerated() where !line.isEmpty {
            context.textPosition = CGPoint(x: origin.x, y: origin.y + CGFloat(index) * height + ascent)
            CTLineDraw(makeLine(line, font: font), context)
        }
    }

    private func makeLine(_ string: String, font: CTFont) -> CTLine {
        let attributes: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): font,
            NSAttributedString.Key(kCTForegroundColorAttributeName as String): color.cgColor,
        ]
        return CTLineCreateWithAttributedString(NSAttributedString(string: string, attributes: attributes) as CFAttributedString)
    }
}
