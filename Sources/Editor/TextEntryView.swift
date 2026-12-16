import AppKit
import Annotation

@MainActor
final class TextEntryView: NSTextView {
    var onResign: (@MainActor () -> Void)?

    override func resignFirstResponder() -> Bool {
        let resigned = super.resignFirstResponder()
        if resigned {
            onResign?()
        }
        return resigned
    }
}

@MainActor
final class TextEntryBox: NSView {
    static let gap: CGFloat = 4

    override func draw(_ dirtyRect: NSRect) {
        let path = NSBezierPath(rect: bounds.insetBy(dx: 0.5, dy: 0.5))
        path.setLineDash([3, 3], count: 2, phase: 0)
        path.lineWidth = 1
        NSColor.white.withAlphaComponent(0.7).setStroke()
        path.stroke()
    }
}

@MainActor
final class TextEntryController: NSObject, NSTextViewDelegate {
    private let model: EditorModel
    private let imageSize: CGSize
    private var box: TextEntryBox?
    private var field: TextEntryView?
    private var top: CGFloat = 0
    private var lineHeight: CGFloat = 0
    private var typingUndo: UndoManager?
    var onFinish: (@MainActor (_ refocus: Bool) -> Void)?

    init(model: EditorModel, imageSize: CGSize) {
        self.model = model
        self.imageSize = imageSize
        super.init()
    }

    var isActive: Bool { field != nil }

    func begin(note: TextNote, in canvas: NSView) {
        guard imageSize.width > 0, imageSize.height > 0 else { return }
        let scale = canvas.bounds.width / imageSize.width
        let font = NSFont.systemFont(ofSize: note.size * scale, weight: .semibold)
        let color = NSColor(cgColor: note.color.cgColor) ?? .systemRed
        lineHeight = ceil(NSLayoutManager().defaultLineHeight(for: font))
        top = canvas.bounds.height - note.origin.y * (canvas.bounds.height / imageSize.height)

        let field = TextEntryView(frame: CGRect(x: TextEntryBox.gap, y: TextEntryBox.gap, width: 4, height: lineHeight))
        field.isRichText = false
        field.importsGraphics = false
        field.allowsUndo = true
        field.drawsBackground = false
        field.isAutomaticQuoteSubstitutionEnabled = false
        field.isAutomaticDashSubstitutionEnabled = false
        field.isAutomaticSpellingCorrectionEnabled = false
        field.isContinuousSpellCheckingEnabled = false
        field.textContainerInset = .zero
        field.textContainer?.lineFragmentPadding = 0
        field.textContainer?.widthTracksTextView = false
        field.textContainer?.heightTracksTextView = false
        field.textContainer?.containerSize = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        field.isHorizontallyResizable = true
        field.isVerticallyResizable = true
        field.maxSize = CGSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        field.font = font
        field.textColor = color
        field.insertionPointColor = color
        field.typingAttributes = [.font: font, .foregroundColor: color]
        typingUndo = UndoManager()
        field.delegate = self
        field.onResign = { [weak self] in
            self?.commit(refocus: false)
        }

        let box = TextEntryBox(frame: .zero)
        box.addSubview(field)
        canvas.addSubview(box)
        self.box = box
        self.field = field
        let x = note.origin.x * scale
        box.setFrameOrigin(CGPoint(x: x - TextEntryBox.gap, y: 0))
        resize()
        canvas.window?.makeFirstResponder(field)
    }

    func commit(refocus: Bool = true) {
        guard let field else { return }
        let text = field.string
        remove()
        model.commitText(text)
        onFinish?(refocus)
    }

    func cancel() {
        guard field != nil else { return }
        remove()
        model.cancelText()
        onFinish?(true)
    }

    func undoTyping() {
        typingUndo?.undo()
    }

    func redoTyping() {
        typingUndo?.redo()
    }

    func undoManager(for view: NSTextView) -> UndoManager? {
        typingUndo
    }

    private func remove() {
        let box = self.box
        let field = self.field
        typingUndo?.removeAllActions()
        typingUndo = nil
        field?.onResign = nil
        field?.delegate = nil
        self.field = nil
        self.box = nil
        box?.isHidden = true
        Task { @MainActor in
            _ = field
            box?.removeFromSuperview()
        }
    }

    private func resize() {
        guard let field, let box, let layout = field.layoutManager, let container = field.textContainer else { return }
        layout.ensureLayout(for: container)
        let used = layout.usedRect(for: container)
        let size = CGSize(width: max(ceil(used.width) + 2, 4), height: max(ceil(used.height), lineHeight))
        field.frame = CGRect(x: TextEntryBox.gap, y: TextEntryBox.gap, width: size.width, height: size.height)
        let boxSize = CGSize(width: size.width + TextEntryBox.gap * 2, height: size.height + TextEntryBox.gap * 2)
        box.frame = CGRect(x: box.frame.minX, y: top + TextEntryBox.gap - boxSize.height, width: boxSize.width, height: boxSize.height)
        box.needsDisplay = true
    }

    func textDidChange(_ notification: Notification) {
        resize()
    }

    func textView(_ textView: NSTextView, doCommandBy commandSelector: Selector) -> Bool {
        let shift = NSApp.currentEvent?.modifierFlags.contains(.shift) ?? false
        switch TextEntryKeys.action(for: commandSelector, shift: shift) {
        case .commit:
            commit()
            return true
        case .newline:
            textView.insertText("\n", replacementRange: textView.selectedRange())
            return true
        case .cancel:
            cancel()
            return true
        case .ignore:
            return true
        case .pass:
            return false
        }
    }
}
