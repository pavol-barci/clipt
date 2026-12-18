import Foundation

public enum SelectionBackground: String, Codable, Sendable {
    case frosted
    case dimmed
}

public struct AppSettings: VersionedSettings {
    public static let schemaVersion = 3
    public static let defaults = AppSettings(shortcut: .defaultCapture, launchAtLogin: false, background: .frosted, frost: 5, dim: 5, previewSeconds: 5)
    public static let frostRange = 0...10
    public static let dimRange = 0...10
    public static let previewRange = 2...10

    public var shortcut: Shortcut
    public var launchAtLogin: Bool
    public var background: SelectionBackground
    public var frost: Int
    public var dim: Int
    public var previewSeconds: Int
    public var showMenuBarIcon: Bool

    public init(
        shortcut: Shortcut,
        launchAtLogin: Bool,
        background: SelectionBackground,
        frost: Int,
        dim: Int = AppSettings.defaultDim,
        previewSeconds: Int,
        showMenuBarIcon: Bool = true
    ) {
        self.shortcut = shortcut
        self.launchAtLogin = launchAtLogin
        self.background = background
        self.frost = frost
        self.dim = dim
        self.previewSeconds = previewSeconds
        self.showMenuBarIcon = showMenuBarIcon
    }

    public static let defaultDim = 5

    /// Frost before 1.1.6 ran 0–16 with one point of blur per step; 0–10 now
    /// spans the old 0–3, so old values scale by 10/3 and stop at 10.
    public static func frost(fromOldScale old: Int) -> Int {
        min(max(Int((Double(old) * 10 / 3).rounded()), frostRange.lowerBound), frostRange.upperBound)
    }

    public static func migrate(fromVersion: Int, data: Data) -> AppSettings? {
        guard fromVersion == 1 || fromVersion == 2, let old = try? JSONDecoder().decode(OldSchema.self, from: data) else { return nil }
        return AppSettings(
            shortcut: old.shortcut,
            launchAtLogin: old.launchAtLogin,
            background: old.background,
            frost: frost(fromOldScale: old.frost),
            previewSeconds: old.previewSeconds,
            showMenuBarIcon: old.showMenuBarIcon ?? true
        ).clamped()
    }

    public func clamped() -> AppSettings {
        var copy = self
        copy.frost = min(max(frost, Self.frostRange.lowerBound), Self.frostRange.upperBound)
        copy.dim = min(max(dim, Self.dimRange.lowerBound), Self.dimRange.upperBound)
        copy.previewSeconds = min(max(previewSeconds, Self.previewRange.lowerBound), Self.previewRange.upperBound)
        return copy
    }
}

/// Schemas 1 and 2: frost on the old 0–16 scale; 2 added the menu bar icon and
/// an Esc setting that is gone now.
private struct OldSchema: Decodable {
    var shortcut: Shortcut
    var launchAtLogin: Bool
    var background: SelectionBackground
    var frost: Int
    var previewSeconds: Int
    var showMenuBarIcon: Bool?
}
