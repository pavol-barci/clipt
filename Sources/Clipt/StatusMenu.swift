import AppKit
import CliptCore

@MainActor
final class StatusMenu: NSObject {
    private let item: NSStatusItem
    private let shortcut: Shortcut
    private let onCapture: @MainActor () -> Void
    private let onHide: @MainActor () -> Void

    init(
        build: BuildInfo,
        shortcut: Shortcut,
        shortcutProblem: String?,
        iconVisible: Bool,
        onCapture: @escaping @MainActor () -> Void,
        onHide: @escaping @MainActor () -> Void
    ) {
        self.shortcut = shortcut
        self.onCapture = onCapture
        self.onHide = onHide
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()

        item.button?.image = LogoMark.menuBarImage()
        item.isVisible = iconVisible

        let menu = NSMenu()
        menu.autoenablesItems = false
        let captureItem = NSMenuItem(title: "Capture \(shortcut.displayString)", action: #selector(capture(_:)), keyEquivalent: "")
        captureItem.target = self
        menu.addItem(captureItem)
        if let shortcutProblem {
            let problem = NSMenuItem(title: shortcutProblem, action: nil, keyEquivalent: "")
            problem.isEnabled = false
            menu.addItem(problem)
        }
        menu.addItem(.separator())
        let hide = NSMenuItem(title: "Hide Menu Bar Icon", action: #selector(hideIcon(_:)), keyEquivalent: "")
        hide.target = self
        menu.addItem(hide)
        menu.addItem(.separator())
        let version = NSMenuItem(title: "Clipt \(build.displayString)", action: nil, keyEquivalent: "")
        version.isEnabled = false
        menu.addItem(version)
        let quit = NSMenuItem(title: "Quit Clipt", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quit.target = NSApp
        menu.addItem(quit)
        item.menu = menu
    }

    var isIconVisible: Bool {
        get { item.isVisible }
        set { item.isVisible = newValue }
    }

    @objc private func capture(_ sender: NSMenuItem) {
        let onCapture = self.onCapture
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            onCapture()
        }
    }

    @objc private func hideIcon(_ sender: NSMenuItem) {
        let shortcut = self.shortcut
        let onHide = self.onHide
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(200))
            let alert = NSAlert()
            alert.messageText = "Hide the menu bar icon?"
            alert.informativeText = "Clipt keeps running and \(shortcut.displayString) still works. To bring the icon back, open Clipt again from Applications or Spotlight."
            alert.addButton(withTitle: "Hide")
            alert.addButton(withTitle: "Cancel")
            NSApp.activate()
            let response = alert.runModal()
            NSApp.hide(nil)
            guard response == .alertFirstButtonReturn, let self else { return }
            self.isIconVisible = false
            onHide()
        }
    }
}
