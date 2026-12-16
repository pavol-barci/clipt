import Foundation

public struct EditorPreferences: VersionedSettings {
    public static let schemaVersion = 2
    public static let defaults = EditorPreferences(toolID: "brush", shapeToolID: "rectangle", colorHex: "#E5534B", customColorHex: nil, widthIndex: 2, hideToolID: "redact")

    public var toolID: String
    public var shapeToolID: String
    public var colorHex: String
    public var customColorHex: String?
    public var widthIndex: Int
    public var hideToolID: String

    public init(toolID: String, shapeToolID: String, colorHex: String, customColorHex: String?, widthIndex: Int, hideToolID: String = "redact") {
        self.toolID = toolID
        self.shapeToolID = shapeToolID
        self.colorHex = colorHex
        self.customColorHex = customColorHex
        self.widthIndex = widthIndex
        self.hideToolID = hideToolID
    }

    public static func migrate(fromVersion: Int, data: Data) -> EditorPreferences? {
        guard fromVersion == 1, let old = try? JSONDecoder().decode(SchemaOne.self, from: data) else { return nil }
        return EditorPreferences(toolID: old.toolID, shapeToolID: old.shapeToolID, colorHex: old.colorHex, customColorHex: old.customColorHex, widthIndex: old.widthIndex)
    }
}

private struct SchemaOne: Decodable {
    var toolID: String
    var shapeToolID: String
    var colorHex: String
    var customColorHex: String?
    var widthIndex: Int
}

extension SettingsSlot {
    public static func editor(store: any SettingsStore) -> SettingsSlot {
        SettingsSlot(store: store, key: "editor.preferences")
    }
}
