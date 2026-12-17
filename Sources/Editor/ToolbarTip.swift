import Foundation
import ToolAPI

struct ToolbarTip: Equatable {
    let id: String
    let title: String
    let keys: String?
    let detail: String?

    static func tool(_ descriptor: ToolDescriptor) -> ToolbarTip {
        ToolbarTip(id: "tool.\(descriptor.id.rawValue)", title: descriptor.name, keys: descriptor.key.uppercased(), detail: descriptor.summary)
    }

    static func group(_ group: ToolGroup) -> ToolbarTip {
        switch group {
        case .shapes: ToolbarTip(id: "group.shapes", title: "Shapes", keys: nil, detail: "Rectangle, ellipse, circle and arrow.")
        case .hide: ToolbarTip(id: "group.hide", title: "Hide content", keys: nil, detail: "Redact or pixelate part of the image.")
        }
    }

    static let close = ToolbarTip(id: "close", title: "Close", keys: "⌘W", detail: "Discards your marks. The clipboard keeps the original capture.")
    static let width = ToolbarTip(id: "width", title: "Line width", keys: "1–6", detail: "Also sets the text size.")
    static let hex = ToolbarTip(id: "hex", title: "Copy HEX", keys: nil, detail: "Copies the current colour's sRGB code.")
    static let colors = ToolbarTip(id: "colors", title: "Colours", keys: "Tab", detail: "Tab takes the colour under the pointer.")
    static let undo = ToolbarTip(id: "undo", title: "Undo", keys: "⌘Z", detail: nil)
    static let redo = ToolbarTip(id: "redo", title: "Redo", keys: "⇧⌘Z", detail: nil)
    static let share = ToolbarTip(id: "share", title: "Share", keys: nil, detail: "AirDrop, Messages, Mail, Notes and more. Closes once sent.")
    static let save = ToolbarTip(id: "save", title: "Save", keys: "⌘S", detail: "As PNG or JPEG, where you choose.")
    static let overflow = ToolbarTip(id: "overflow", title: "More tools", keys: nil, detail: "Tools you hid from the toolbar.")
    static func selectText(_ phase: LiveTextPhase) -> ToolbarTip {
        let detail = phase == .ready(hasText: false) ? "No text found in this screenshot." : "Select and copy text in the screenshot. Hold ⌥ to select text for a moment."
        return ToolbarTip(id: "select-text", title: "Select Text", keys: "⌥", detail: detail)
    }

    static let copy = ToolbarTip(id: "copy", title: "Copy", keys: "⌘C", detail: "Copies the marked-up image and closes.")
}

extension EditorModel {
    static let tipDelay: Duration = .milliseconds(700)
    static let tipWarmth: TimeInterval = 0.5

    func hoverBegan(_ tip: ToolbarTip) {
        guard !isEditingToolbar else { return }
        hovered = tip.id
        pendingTip = tip
        guard openMenu == nil else { return }
        let warm = self.tip != nil || tipHiddenAt.map { now().timeIntervalSince($0) < Self.tipWarmth } == true
        if warm {
            setTip(tip)
        } else {
            scheduleTip?(tip.id)
        }
    }

    func hoverRow(_ id: String, inside: Bool) {
        if inside {
            hovered = id
        } else if hovered == id {
            hovered = nil
        }
    }

    func hoverEnded(_ id: String) {
        guard hovered == id else { return }
        hovered = nil
        pendingTip = nil
        if tip != nil {
            tipHiddenAt = now()
            setTip(nil)
        }
    }

    func tipDue(_ id: String) {
        guard openMenu == nil, hovered == id, let pending = pendingTip, pending.id == id else { return }
        setTip(pending)
    }

    func hideTip() {
        pendingTip = nil
        tipHiddenAt = nil
        setTip(nil)
    }

    private func setTip(_ tip: ToolbarTip?) {
        guard self.tip != tip else { return }
        self.tip = tip
        onTipChanged?(tip)
    }
}
