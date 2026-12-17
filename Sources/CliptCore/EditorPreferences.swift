import Foundation

public struct EditorPreferences: VersionedSettings {
    public static let schemaVersion = 3
    public static let defaults = EditorPreferences(toolID: "brush", shapeToolID: "rectangle", colorHex: "#E5534B", customColorHex: nil, widthIndex: 2, hideToolID: "redact")

    public var toolID: String
    public var shapeToolID: String
    public var colorHex: String
    public var customColorHex: String?
    public var widthIndex: Int
    public var hideToolID: String
    public var toolbarOrder: [String]
    public var toolbarHidden: [String]

    public init(toolID: String, shapeToolID: String, colorHex: String, customColorHex: String?, widthIndex: Int, hideToolID: String = "redact", toolbarOrder: [String] = [], toolbarHidden: [String] = []) {
        self.toolID = toolID
        self.shapeToolID = shapeToolID
        self.colorHex = colorHex
        self.customColorHex = customColorHex
        self.widthIndex = widthIndex
        self.hideToolID = hideToolID
        self.toolbarOrder = toolbarOrder
        self.toolbarHidden = toolbarHidden
    }

    public static func migrate(fromVersion: Int, data: Data) -> EditorPreferences? {
        switch fromVersion {
        case 1:
            guard let old = try? JSONDecoder().decode(SchemaOne.self, from: data) else { return nil }
            return EditorPreferences(toolID: old.toolID, shapeToolID: old.shapeToolID, colorHex: old.colorHex, customColorHex: old.customColorHex, widthIndex: old.widthIndex)
        case 2:
            guard let old = try? JSONDecoder().decode(SchemaTwo.self, from: data) else { return nil }
            return EditorPreferences(toolID: old.toolID, shapeToolID: old.shapeToolID, colorHex: old.colorHex, customColorHex: old.customColorHex, widthIndex: old.widthIndex, hideToolID: old.hideToolID)
        default:
            return nil
        }
    }
}

private struct SchemaOne: Decodable {
    var toolID: String
    var shapeToolID: String
    var colorHex: String
    var customColorHex: String?
    var widthIndex: Int
}

private struct SchemaTwo: Decodable {
    var toolID: String
    var shapeToolID: String
    var colorHex: String
    var customColorHex: String?
    var widthIndex: Int
    var hideToolID: String
}

extension SettingsSlot {
    public static func editor(store: any SettingsStore) -> SettingsSlot {
        SettingsSlot(store: store, key: "editor.preferences")
    }
}
