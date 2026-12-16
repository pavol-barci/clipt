import AppKit
import Annotation

@MainActor
final class ColorPanelBridge: NSObject {
    private var onPick: (@MainActor (StyleColor) -> Void)?

    func show(for window: NSWindow, current: StyleColor, onPick: @escaping @MainActor (StyleColor) -> Void) {
        let panel = NSColorPanel.shared
        panel.setTarget(nil)
        panel.setAction(nil)
        panel.showsAlpha = false
        panel.isContinuous = true
        panel.color = NSColor(cgColor: current.cgColor) ?? .systemRed
        panel.level = NSWindow.Level(rawValue: window.level.rawValue + 1)
        self.onPick = onPick
        panel.setTarget(self)
        panel.setAction(#selector(colorChanged(_:)))
        panel.makeKeyAndOrderFront(nil)
    }

    @objc func colorChanged(_ sender: NSColorPanel) {
        guard let color = sender.color.usingColorSpace(.sRGB) else { return }
        let picked = StyleColor(red: Double(color.redComponent), green: Double(color.greenComponent), blue: Double(color.blueComponent))
        onPick?(StyleColor(hex: picked.hex) ?? picked)
    }

    var isVisible: Bool {
        onPick != nil && NSColorPanel.shared.isVisible
    }

    func close() {
        guard onPick != nil else { return }
        let panel = NSColorPanel.shared
        panel.setTarget(nil)
        panel.setAction(nil)
        panel.orderOut(nil)
        onPick = nil
    }
}
