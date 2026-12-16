import AppKit
import CliptCore

@MainActor
final class StatusMenu: NSObject {
    private let item: NSStatusItem
    private let onCapture: @MainActor () -> Void

    init(build: BuildInfo, shortcut: Shortcut, shortcutProblem: String?, onCapture: @escaping @MainActor () -> Void) {
        self.onCapture = onCapture
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()

        let image = NSImage(systemSymbolName: "scissors", accessibilityDescription: "Clipt")
        image?.isTemplate = true
        item.button?.image = image

        let menu = NSMenu()
        menu.autoenablesItems = false
        let capture = NSMenuItem(title: "Capture \(shortcut.displayString)", action: #selector(capture(_:)), keyEquivalent: "")
        capture.target = self
        menu.addItem(capture)
        if let shortcutProblem {
            let problem = NSMenuItem(title: shortcutProblem, action: nil, keyEquivalent: "")
            problem.isEnabled = false
            menu.addItem(problem)
        }
        menu.addItem(.separator())
        let version = NSMenuItem(title: "Clipt \(build.displayString)", action: nil, keyEquivalent: "")
        version.isEnabled = false
        menu.addItem(version)
        let quit = NSMenuItem(title: "Quit Clipt", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quit.target = NSApp
        menu.addItem(quit)
        item.menu = menu
    }

    @objc private func capture(_ sender: NSMenuItem) {
        let onCapture = self.onCapture
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(300))
            onCapture()
        }
    }
}
