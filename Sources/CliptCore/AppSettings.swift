import Foundation

public enum SelectionBackground: String, Codable, Sendable {
    case frosted
    case dimmed
}

public struct AppSettings: VersionedSettings {
    public static let schemaVersion = 1
    public static let defaults = AppSettings(shortcut: .defaultCapture, launchAtLogin: false, background: .frosted, frost: 4, previewSeconds: 5)
    public static let frostRange = 0...16
    public static let previewRange = 2...10

    public var shortcut: Shortcut
    public var launchAtLogin: Bool
    public var background: SelectionBackground
    public var frost: Int
    public var previewSeconds: Int

    public init(shortcut: Shortcut, launchAtLogin: Bool, background: SelectionBackground, frost: Int, previewSeconds: Int) {
        self.shortcut = shortcut
        self.launchAtLogin = launchAtLogin
        self.background = background
        self.frost = frost
        self.previewSeconds = previewSeconds
    }

    public func clamped() -> AppSettings {
        var copy = self
        copy.frost = min(max(frost, Self.frostRange.lowerBound), Self.frostRange.upperBound)
        copy.previewSeconds = min(max(previewSeconds, Self.previewRange.lowerBound), Self.previewRange.upperBound)
        return copy
    }
}
