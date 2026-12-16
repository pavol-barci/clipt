import AppKit
import CliptCore

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let log = Log.logger("app")
    private var statusMenu: StatusMenu?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let build = BuildInfo.current
        log.notice("Clipt \(build.displayString, privacy: .public) starting")
        statusMenu = StatusMenu(build: build)
    }
}
