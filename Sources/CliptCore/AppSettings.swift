import Foundation

public enum SelectionBackground: String, Codable, Sendable {
    case frosted
    case dimmed
}

public enum EscapeAction: String, Codable, Sendable {
    case discard
    case copy
}

public struct AppSettings: VersionedSettings {
    public static let schemaVersion = 2
    public static let defaults = AppSettings(shortcut: .defaultCapture, launchAtLogin: false, background: .frosted, frost: 4, previewSeconds: 5)
    public static let frostRange = 0...16
    public static let previewRange = 2...10

    public var shortcut: Shortcut
    public var launchAtLogin: Bool
    public var background: SelectionBackground
    public var frost: Int
    public var previewSeconds: Int
    public var showMenuBarIcon: Bool
    public var escapeAction: EscapeAction

    public init(
        shortcut: Shortcut,
        launchAtLogin: Bool,
        background: SelectionBackground,
        frost: Int,
        previewSeconds: Int,
        showMenuBarIcon: Bool = true,
        escapeAction: EscapeAction = .discard
    ) {
        self.shortcut = shortcut
        self.launchAtLogin = launchAtLogin
        self.background = background
        self.frost = frost
        self.previewSeconds = previewSeconds
        self.showMenuBarIcon = showMenuBarIcon
        self.escapeAction = escapeAction
    }

    public static func migrate(fromVersion: Int, data: Data) -> AppSettings? {
        guard fromVersion == 1, let old = try? JSONDecoder().decode(SchemaOne.self, from: data) else { return nil }
        return AppSettings(shortcut: old.shortcut, launchAtLogin: old.launchAtLogin, background: old.background, frost: old.frost, previewSeconds: old.previewSeconds)
    }

    public func clamped() -> AppSettings {
        var copy = self
        copy.frost = min(max(frost, Self.frostRange.lowerBound), Self.frostRange.upperBound)
        copy.previewSeconds = min(max(previewSeconds, Self.previewRange.lowerBound), Self.previewRange.upperBound)
        return copy
    }
}

private struct SchemaOne: Decodable {
    var shortcut: Shortcut
    var launchAtLogin: Bool
    var background: SelectionBackground
    var frost: Int
    var previewSeconds: Int
}
