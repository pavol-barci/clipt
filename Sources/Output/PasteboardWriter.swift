import AppKit
import Imaging

@MainActor
public enum PasteboardWriter {
    @discardableResult
    public static func copyPNG(_ image: CGImage, to pasteboard: NSPasteboard = .general) -> Bool {
        guard let data = ImageEncoder.png(image) else { return false }
        pasteboard.clearContents()
        return pasteboard.setData(data, forType: .png)
    }
}
