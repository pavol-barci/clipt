import Foundation
import Testing
@testable import CliptCore

@MainActor
@Suite struct EditorPreferencesTests {
    @Test func editorPreferenceDefaults() {
        #expect(EditorPreferences.defaults.toolID == "brush")
        #expect(EditorPreferences.defaults.shapeToolID == "rectangle")
        #expect(EditorPreferences.defaults.colorHex == "#FF3B30")
        #expect(EditorPreferences.defaults.customColorHex == nil)
        #expect(EditorPreferences.defaults.widthIndex == 2)
    }

    @Test func editorSlotUsesItsKey() {
        let store = InMemorySettingsStore()
        let slot = SettingsSlot.editor(store: store)
        let value = EditorPreferences(toolID: "arrow", shapeToolID: "arrow", colorHex: "#112233", customColorHex: "#112233", widthIndex: 4)
        slot.save(value)
        #expect(store.keys == ["editor.preferences"])
        #expect(slot.load(EditorPreferences.self) == value)
    }
}
