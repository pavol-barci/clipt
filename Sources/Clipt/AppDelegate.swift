import AppKit
import CaptureAPI
import CarbonHotkey
import CliptCore
import ScreenCaptureKitCapture

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private static let screenRecordingPane = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ScreenCapture")!

    private let log = Log.logger("app")
    private var settings = AppSettings.defaults
    private var flow: CaptureFlow?
    private let hotkeys = CarbonHotkeyRegistrar()
    private var statusMenu: StatusMenu?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let build = BuildInfo.current
        log.notice("Clipt \(build.displayString, privacy: .public) starting")
        settings = SettingsSlot.app(store: UserDefaultsSettingsStore()).load(AppSettings.self).clamped()

        let capturer = ScreenCaptureKitCapturer(excludingBundleID: Bundle.main.bundleIdentifier ?? "net.barci.clipt")
        let flow = CaptureFlow(
            capturer: capturer,
            settings: { [weak self] in self?.settings ?? .defaults },
            onFailure: { [weak self] error in self?.showFailure(error) }
        )
        self.flow = flow

        let problem = registerShortcut(settings.shortcut, flow: flow)
        statusMenu = StatusMenu(build: build, shortcut: settings.shortcut, shortcutProblem: problem) { [weak flow] in
            flow?.shortcutPressed()
        }
    }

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

    private static func message(for error: Error, shortcut: Shortcut) -> String {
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

    private func showFailure(_ error: CaptureError) {
        if error == .permissionRequested {
            log.notice("Screen Recording requested from macOS")
            return
        }
        flow?.isPaused = true
        Task { @MainActor [weak self] in
            self?.presentAlert(for: error)
        }
    }

    private func presentAlert(for error: CaptureError) {
        defer { flow?.isPaused = false }
        let alert = NSAlert()
        switch error {
        case .permissionRequested:
            return
        case .permissionDenied:
            alert.messageText = "Clipt needs Screen Recording"
            alert.informativeText = "Allow Clipt in System Settings → Privacy & Security → Screen Recording, then quit and reopen Clipt."
            alert.addButton(withTitle: "Open System Settings")
            alert.addButton(withTitle: "OK")
        case .displayNotFound:
            alert.messageText = "Couldn't capture the screen"
            alert.informativeText = "The display under the pointer wasn't found."
            alert.addButton(withTitle: "OK")
        case .failed(let reason):
            alert.messageText = "Couldn't capture the screen"
            alert.informativeText = reason
            alert.addButton(withTitle: "OK")
        }
        NSApp.activate()
        let response = alert.runModal()
        if error == .permissionDenied, response == .alertFirstButtonReturn {
            NSWorkspace.shared.open(Self.screenRecordingPane)
        } else {
            NSApp.hide(nil)
        }
    }
}
