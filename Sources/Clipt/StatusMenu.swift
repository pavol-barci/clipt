import AppKit
import CliptCore

@MainActor
final class StatusMenu: NSObject {
    private let item: NSStatusItem

    init(build: BuildInfo) {
        item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        super.init()

        let image = NSImage(systemSymbolName: "scissors", accessibilityDescription: "Clipt")
        image?.isTemplate = true
        item.button?.image = image

        let menu = NSMenu()
        menu.autoenablesItems = false
        let version = NSMenuItem(title: "Clipt \(build.displayString)", action: nil, keyEquivalent: "")
        version.isEnabled = false
        menu.addItem(version)
        menu.addItem(.separator())
        let quit = NSMenuItem(title: "Quit Clipt", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        quit.target = NSApp
        menu.addItem(quit)
        item.menu = menu
    }
}
