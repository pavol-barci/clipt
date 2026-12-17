import Foundation
import Testing
@testable import CliptCore

@MainActor
@Suite struct EditorPreferencesTests {
    @Test func editorPreferenceDefaults() {
        #expect(EditorPreferences.defaults.toolID == "brush")
        #expect(EditorPreferences.defaults.shapeToolID == "rectangle")
        #expect(EditorPreferences.defaults.colorHex == "#E5534B")
        #expect(EditorPreferences.defaults.customColorHex == nil)
        #expect(EditorPreferences.defaults.widthIndex == 2)
        #expect(EditorPreferences.defaults.hideToolID == "redact")
    }

    @Test func editorSlotUsesItsKey() {
        let store = InMemorySettingsStore()
        let slot = SettingsSlot.editor(store: store)
        let value = EditorPreferences(toolID: "arrow", shapeToolID: "arrow", colorHex: "#112233", customColorHex: "#112233", widthIndex: 4)
        slot.save(value)
        #expect(store.keys == ["editor.preferences"])
        #expect(slot.load(EditorPreferences.self) == value)
    }

    @Test func layoutRoundTrips() {
        let slot = SettingsSlot.editor(store: InMemorySettingsStore())
        let value = EditorPreferences(toolID: "brush", shapeToolID: "rectangle", colorHex: "#E5534B", customColorHex: nil, widthIndex: 2, toolbarOrder: ["group.hide", "tool.brush"], toolbarHidden: ["tool.text"])
        slot.save(value)
        #expect(slot.load(EditorPreferences.self) == value)
        #expect(EditorPreferences.defaults.toolbarOrder == [])
        #expect(EditorPreferences.defaults.toolbarHidden == [])
    }
}

@MainActor
@Suite struct EditorPreferencesMigrationTests {
    @Test func preferencesV1Migrate() throws {
        let store = InMemorySettingsStore()
        store.set(try envelope(version: 1, payload: ##"{"toolID":"arrow","shapeToolID":"circle","colorHex":"#112233","customColorHex":"#112233","widthIndex":4}"##), forKey: "editor.preferences")
        let loaded = SettingsSlot.editor(store: store).load(EditorPreferences.self)
        #expect(loaded == EditorPreferences(toolID: "arrow", shapeToolID: "circle", colorHex: "#112233", customColorHex: "#112233", widthIndex: 4, hideToolID: "redact"))
    }

    @Test func schemaTwoCarriesOver() throws {
        let store = InMemorySettingsStore()
        store.set(try envelope(version: 2, payload: ##"{"toolID":"arrow","shapeToolID":"circle","colorHex":"#112233","customColorHex":null,"widthIndex":4,"hideToolID":"pixelate"}"##), forKey: "editor.preferences")
        let loaded = SettingsSlot.editor(store: store).load(EditorPreferences.self)
        #expect(loaded.toolID == "arrow")
        #expect(loaded.hideToolID == "pixelate")
        #expect(loaded.widthIndex == 4)
        #expect(loaded.toolbarOrder == [])
        #expect(loaded.toolbarHidden == [])
    }
}
