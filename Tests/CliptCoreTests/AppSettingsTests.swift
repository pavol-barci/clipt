import Foundation
import Testing
@testable import CliptCore

@Suite struct AppSettingsTests {
    @Test func appDefaults() {
        #expect(AppSettings.defaults == AppSettings(shortcut: .defaultCapture, launchAtLogin: false, background: .frosted, frost: 4, previewSeconds: 5))
    }

    @Test func clampsOutOfRangeValues() {
        var s = AppSettings.defaults
        s.frost = 40
        s.previewSeconds = 0
        #expect(s.clamped().frost == 16)
        #expect(s.clamped().previewSeconds == 2)
    }

    @Test @MainActor func appSlotUsesKey() {
        let store = InMemorySettingsStore()
        SettingsSlot.app(store: store).save(AppSettings.defaults)
        #expect(store.keys == ["app.settings"])
    }

    @Test @MainActor func appSettingsRoundTrip() {
        let store = InMemorySettingsStore()
        var s = AppSettings.defaults
        s.background = .dimmed
        s.shortcut = Shortcut(keyCode: 21, modifiers: [.control, .option])
        SettingsSlot.app(store: store).save(s)
        #expect(SettingsSlot.app(store: store).load(AppSettings.self) == s)
    }

    @Test func schemaOneMigratesWithIconShown() throws {
        let v1 = #"{"shortcut":{"keyCode":21,"modifiers":6},"launchAtLogin":true,"background":"dimmed","frost":7,"previewSeconds":3}"#
        let migrated = try #require(AppSettings.migrate(fromVersion: 1, data: Data(v1.utf8)))
        #expect(migrated == AppSettings(shortcut: Shortcut(keyCode: 21, modifiers: [.control, .option]), launchAtLogin: true, background: .dimmed, frost: 7, previewSeconds: 3, showMenuBarIcon: true))
    }

    @Test func defaultsShowIconAndDiscardOnEscape() {
        #expect(AppSettings.defaults.showMenuBarIcon)
        #expect(AppSettings.defaults.escapeAction == .discard)
    }

    @Test @MainActor func schemaOneStoredValueLoadsMigrated() throws {
        let store = InMemorySettingsStore()
        let payload = Data(#"{"shortcut":{"keyCode":19,"modifiers":9},"launchAtLogin":false,"background":"frosted","frost":2,"previewSeconds":8}"#.utf8)
        store.set(try JSONSerialization.data(withJSONObject: ["version": 1, "payload": payload.base64EncodedString()] as [String: Any]), forKey: "app.settings")
        let loaded = SettingsSlot.app(store: store).load(AppSettings.self)
        #expect(loaded.frost == 2)
        #expect(loaded.previewSeconds == 8)
        #expect(loaded.showMenuBarIcon)
    }
}
