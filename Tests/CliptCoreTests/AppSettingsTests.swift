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
}
