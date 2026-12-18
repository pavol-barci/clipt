import AppKit
import CliptCore
import Observation
import SwiftUI

@MainActor
public final class SettingsWindowController {
    static let width: CGFloat = 520
    private let model: SettingsModel
    private var window: SettingsPanel?
    private var host: NSView?
    private var keyObserver: (any NSObjectProtocol)?
    private var activationObserver: (any NSObjectProtocol)?
    private var activeObserver: (any NSObjectProtocol)?
    public var othersOpen: @MainActor () -> Bool = { false }
    private let log = Log.logger("settings")

    public var isVisible: Bool {
        window?.isVisible ?? false
    }

    public init(model: SettingsModel) {
        self.model = model
    }

    public func show() {
        model.refresh()
        let window = window ?? makeWindow()
        self.window = window
        if !window.isVisible {
            center(window)
        }
        NSApp.unhide(nil)
        window.level = .floating
        window.orderFrontRegardless()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        clearActiveObserver()
        Task { @MainActor [weak self, weak window] in
            if let window, window.isVisible, !window.isKeyWindow {
                window.makeKeyAndOrderFront(nil)
            }
            try? await Task.sleep(for: .milliseconds(300))
            if let window, window.isVisible {
                self?.log.info("Settings focus: app active \(NSApp.isActive, privacy: .public), window key \(window.isKeyWindow, privacy: .public)")
            }
        }
        if !NSApp.isActive {
            activeObserver = NotificationCenter.default.addObserver(forName: NSApplication.didBecomeActiveNotification, object: nil, queue: .main) { [weak self, weak window] _ in
                MainActor.assumeIsolated {
                    if let window, window.isVisible, self?.othersOpen() == false {
                        window.makeKeyAndOrderFront(nil)
                    }
                    self?.clearActiveObserver()
                }
            }
        }
        log.info("Settings opened")
    }

    public func close() {
        guard let window, window.isVisible else { return }
        clearActiveObserver()
        model.windowClosed()
        window.orderOut(nil)
        window.level = .normal
        if !othersOpen() {
            NSApp.hide(nil)
        }
        log.info("Settings closed")
    }

    private func clearActiveObserver() {
        if let activeObserver {
            NotificationCenter.default.removeObserver(activeObserver)
        }
        activeObserver = nil
    }

    private func makeWindow() -> SettingsPanel {
        let host = NSHostingView(rootView: SettingsView(model: model) { [weak self] in self?.close() })
        let window = Self.glassPanel(hosting: host, width: Self.width)
        window.model = model
        window.onClose = { [weak self] in self?.close() }
        self.host = host
        trackSize()
        keyObserver = NotificationCenter.default.addObserver(forName: NSWindow.didBecomeKeyNotification, object: window, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.model.refresh()
            }
        }
        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main) { [weak window] note in
            let app = note.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            let isOther = app?.processIdentifier != ProcessInfo.processInfo.processIdentifier
            MainActor.assumeIsolated {
                if isOther {
                    window?.level = .normal
                }
            }
        }
        return window
    }

    /// A borderless rounded Liquid Glass window sized to the SwiftUI content.
    static func glassPanel<Content: View>(hosting host: NSHostingView<Content>, width: CGFloat) -> SettingsPanel {
        host.sizingOptions = [.intrinsicContentSize]
        let size = CGSize(width: width, height: host.fittingSize.height)
        let window = SettingsPanel(size: size)
        let bounds = CGRect(origin: .zero, size: size)
        let glass = NSGlassEffectView(frame: bounds)
        glass.cornerRadius = 28
        glass.autoresizingMask = [.width, .height]
        host.frame = bounds
        host.autoresizingMask = [.width, .height]
        glass.contentView = host
        let shape = NSView(frame: bounds)
        shape.wantsLayer = true
        shape.layer?.cornerRadius = 28
        shape.layer?.cornerCurve = .continuous
        shape.layer?.masksToBounds = true
        shape.addSubview(glass)
        window.contentView = shape
        return window
    }

    private func trackSize() {
        let model = model
        withObservationTracking {
            _ = (model.loginStatus, model.loginFailed)
        } onChange: {
            Task { @MainActor [weak self] in
                self?.fitHeight()
                self?.trackSize()
            }
        }
    }

    private func fitHeight() {
        guard let window, let host else { return }
        host.layoutSubtreeIfNeeded()
        let height = host.fittingSize.height
        let frame = window.frame
        guard abs(frame.height - height) > 0.5 else { return }
        window.setFrame(CGRect(x: frame.minX, y: frame.maxY - height, width: frame.width, height: height), display: true, animate: window.isVisible)
    }

    private func center(_ window: NSWindow) {
        let mouse = NSEvent.mouseLocation
        let screen = NSScreen.screens.first { $0.frame.contains(mouse) } ?? NSScreen.main
        guard let visible = screen?.visibleFrame else {
            window.center()
            return
        }
        let size = window.frame.size
        window.setFrameOrigin(CGPoint(x: visible.midX - size.width / 2, y: visible.midY - size.height / 2))
    }
}
