import Foundation

public struct EditorPreferences: VersionedSettings {
    public static let schemaVersion = 1
    public static let defaults = EditorPreferences(toolID: "brush", shapeToolID: "rectangle", colorHex: "#FF3B30", customColorHex: nil, widthIndex: 2)

    public var toolID: String
    public var shapeToolID: String
    public var colorHex: String
    public var customColorHex: String?
    public var widthIndex: Int

    public init(toolID: String, shapeToolID: String, colorHex: String, customColorHex: String?, widthIndex: Int) {
        self.toolID = toolID
        self.shapeToolID = shapeToolID
        self.colorHex = colorHex
        self.customColorHex = customColorHex
        self.widthIndex = widthIndex
    }
}

extension SettingsSlot {
    public static func editor(store: any SettingsStore) -> SettingsSlot {
        SettingsSlot(store: store, key: "editor.preferences")
    }
}
