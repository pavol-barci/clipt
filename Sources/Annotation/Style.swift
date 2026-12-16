import CoreGraphics
import Foundation

public struct StyleColor: Codable, Sendable, Hashable {
    public var red: Double
    public var green: Double
    public var blue: Double
    public var alpha: Double

    public init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red
        self.green = green
        self.blue = blue
        self.alpha = alpha
    }

    public init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xff) / 255,
            green: Double((hex >> 8) & 0xff) / 255,
            blue: Double(hex & 0xff) / 255
        )
    }

    public static let presets: [StyleColor] = [0xe5534b, 0xec8a3a, 0xe8c547, 0x57a773, 0x4a90e2, 0x9b72cf, 0xf5f5f7, 0x1d1d1f].map { StyleColor(hex: $0) }
    public static let legacyPresets: [StyleColor] = [0xff3b30, 0xff9500, 0xffcc00, 0x34c759, 0x0a84ff, 0xbf5af2, 0xffffff, 0x000000].map { StyleColor(hex: $0) }

    public var updatedPreset: StyleColor {
        guard let index = Self.legacyPresets.firstIndex(of: self) else { return self }
        return Self.presets[index]
    }

    public var cgColor: CGColor {
        CGColor(srgbRed: red, green: green, blue: blue, alpha: alpha)
    }

    public var hex: String {
        let digits = [red, green, blue].map { component in
            String(format: "%02X", Int(min(max((component * 255).rounded(), 0), 255)))
        }
        return "#" + digits.joined()
    }

    public init?(hex: String) {
        let digits = hex.hasPrefix("#") ? String(hex.dropFirst()) : hex
        guard digits.count == 6, digits.allSatisfy(\.isHexDigit), let value = UInt32(digits, radix: 16) else { return nil }
        self.init(hex: value)
    }
}

public struct Style: Sendable, Equatable {
    public static let widths: [CGFloat] = [2, 3, 5, 8, 12, 18]
    public static let textSizes: [CGFloat] = [13, 16, 20, 26, 34, 44]

    public var color: StyleColor
    public var widthIndex: Int
    public var pixelsPerPoint: CGFloat

    public init(color: StyleColor, widthIndex: Int, pixelsPerPoint: CGFloat) {
        self.color = color
        self.widthIndex = widthIndex
        self.pixelsPerPoint = pixelsPerPoint
    }

    public var clampedWidthIndex: Int {
        min(max(widthIndex, 0), Self.widths.count - 1)
    }

    public var lineWidth: CGFloat {
        Self.widths[clampedWidthIndex] * pixelsPerPoint
    }
}
