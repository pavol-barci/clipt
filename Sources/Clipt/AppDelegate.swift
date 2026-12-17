import AppKit
import CaptureAPI
import CarbonHotkey
import CliptCore
import NotchPreview
import ScreenCaptureKitCapture
import SettingsWindow
import StandardTools
import ToolAPI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let screenRecordingPane = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!

    private let log = Log.logger("app")
    private(set) var settings = AppSettings.defaults
    private var flow: CaptureFlow?
    private var capturer: ScreenCaptureKitCapturer?
    private var settingsWindow: SettingsWindowController?
    private let installCleanup = InstallCleanup()
    private let hotkeys = CarbonHotkeyRegistrar()
    private var statusMenu: StatusMenu?
    private let settingsSlot = SettingsSlot.app(store: UserDefaultsSettingsStore())

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.mainMenu = MainMenu.make()
        let build = BuildInfo.current
        log.notice("Clipt \(build.displayString, privacy: .public) starting")
        settings = settingsSlot.load(AppSettings.self).clamped()

        let capturer = ScreenCaptureKitCapturer(excludingBundleID: Bundle.main.bundleIdentifier ?? "net.barci.clipt")
        let flow = CaptureFlow(
            capturer: capturer,
            presenter: NotchPresenter(),
            tools: try! ToolRegistry([BrushTool(), RectangleTool(), EllipseTool(), CircleTool(), ArrowTool(), TextTool(), RedactTool(), PixelateTool()]),
            settings: { [weak self] in self?.settings ?? .defaults },
            editorSlot: SettingsSlot.editor(store: UserDefaultsSettingsStore()),
            openSettings: { _ = NSWorkspace.shared.open(Self.screenRecordingPane) }
        )
        self.flow = flow
        self.capturer = capturer

        let problem = registerShortcut(settings.shortcut, flow: flow)
        statusMenu = StatusMenu(
            build: build,
            shortcut: settings.shortcut,
            shortcutProblem: problem,
            iconVisible: settings.showMenuBarIcon,
            onCapture: { [weak flow] in flow?.shortcutPressed() },
            onSettings: { [weak self] in self?.showSettings() },
            onHide: { [weak self] in self?.setMenuBarIconShown(false) }
        )
        let settingsWindow = SettingsWindowController(model: SettingsModel(host: self, loginItem: SystemLoginItem(), build: build))
        settingsWindow.othersOpen = { [weak flow] in flow?.isEditorOpen ?? false }
        flow.othersOpen = { [weak settingsWindow] in settingsWindow?.isVisible ?? false }
        self.settingsWindow = settingsWindow
        installCleanup.run()
        if !settings.showMenuBarIcon {
            log.notice("Menu bar icon hidden; open Clipt again to show it")
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !settings.showMenuBarIcon {
            statusMenu?.isIconVisible = true
            setMenuBarIconShown(true)
        }
        showSettings()
        return false
    }

    private func showSettings() {
        settingsWindow?.show()
    }

    private func setMenuBarIconShown(_ shown: Bool) {
        settings.showMenuBarIcon = shown
        settingsSlot.save(settings)
        log.notice("Menu bar icon \(shown ? "shown" : "hidden", privacy: .public)")
    }

    @discardableResult
    private func registerShortcut(_ shortcut: Shortcut, flow: CaptureFlow) -> String? {
        do {
            try hotkeys.register(shortcut) { [weak flow] in
                flow?.shortcutPressed()
            }
            log.notice("Shortcut \(shortcut.displayString, privacy: .public) registered")
            return nil
        } catch {
            let message = Self.message(for: error, shortcut: shortcut)
            log.error("\(message, privacy: .public)")
            return message
        }
    }

    static func message(for error: Error, shortcut: Shortcut) -> String {
        switch error as? HotkeyError {
        case .alreadyInUse:
            return "Shortcut \(shortcut.displayString) unavailable: already used by another app"
        case .invalidShortcut:
            return "Shortcut \(shortcut.displayString) needs ⌘, ⌃ or ⌥"
        case .failed(let status):
            return "Shortcut \(shortcut.displayString) unavailable (error \(status))"
        case nil:
            return "Shortcut \(shortcut.displayString) unavailable"
        }
    }
}

extension AppDelegate: SettingsHost {
    func apply(_ settings: AppSettings) {
        let previous = self.settings
        let next = settings.clamped()
        self.settings = next
        settingsSlot.save(next)
        statusMenu?.isIconVisible = next.showMenuBarIcon
        if previous.background != next.background { log.notice("Background \(next.background.rawValue, privacy: .public)") }
        if previous.frost != next.frost { log.notice("Frost \(next.frost, privacy: .public)") }
        if previous.previewSeconds != next.previewSeconds { log.notice("Preview \(next.previewSeconds, privacy: .public) s") }
        if previous.escapeAction != next.escapeAction { log.notice("Esc in the editor \(next.escapeAction.rawValue, privacy: .public)") }
        if previous.showMenuBarIcon != next.showMenuBarIcon { log.notice("Menu bar icon \(next.showMenuBarIcon ? "shown" : "hidden", privacy: .public)") }
        if previous.launchAtLogin != next.launchAtLogin { log.notice("Launch at login \(next.launchAtLogin ? "on" : "off", privacy: .public)") }
    }

    func suspendShortcut() {
        hotkeys.unregister()
        log.notice("Shortcut paused while recording")
    }

    func resumeShortcut() {
        guard let flow else { return }
        let problem = registerShortcut(settings.shortcut, flow: flow)
        statusMenu?.update(shortcut: settings.shortcut, problem: problem)
    }

    func setShortcut(_ shortcut: Shortcut) -> ShortcutProblem? {
        guard let flow else { return .failed }
        do {
            try hotkeys.register(shortcut) { [weak flow] in
                flow?.shortcutPressed()
            }
            log.notice("Shortcut \(shortcut.displayString, privacy: .public) registered")
            statusMenu?.update(shortcut: shortcut, problem: nil)
            return nil
        } catch {
            log.error("\(Self.message(for: error, shortcut: shortcut), privacy: .public)")
            resumeShortcut()
            switch error as? HotkeyError {
            case .alreadyInUse: return .inUse
            case .invalidShortcut: return .invalid
            default: return .failed
            }
        }
    }

    var screenRecordingAllowed: Bool {
        capturer?.permission == .granted
    }

    func openScreenRecordingSettings() {
        _ = NSWorkspace.shared.open(Self.screenRecordingPane)
    }
}
