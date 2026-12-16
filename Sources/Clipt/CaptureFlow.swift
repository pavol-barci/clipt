import AppKit
import CaptureAPI
import CliptCore
import Imaging
import Output
import Overlay

@MainActor
final class CaptureFlow {
    private let capturer: any ScreenCapturer
    private let settings: @MainActor () -> AppSettings
    private let onFailure: @MainActor (CaptureError) -> Void
    private let log = Log.logger("flow")
    private var session = CaptureSession()
    private var frame: Frame?
    private var selection: CGRect?
    private var overlay: OverlayController?
    private var failure: CaptureError?
    private var pressedAt = Date()

    var isPaused = false

    init(capturer: any ScreenCapturer, settings: @escaping @MainActor () -> AppSettings, onFailure: @escaping @MainActor (CaptureError) -> Void) {
        self.capturer = capturer
        self.settings = settings
        self.onFailure = onFailure
    }

    func shortcutPressed() {
        guard !isPaused else {
            log.debug("Ignored shortcut while an alert is open")
            return
        }
        if session.phase == .idle || session.phase == .previewing {
            pressedAt = Date()
        }
        send(.shortcut)
    }

    private func send(_ event: CaptureEvent) {
        let before = session.phase
        let commands = session.handle(event)
        if session.phase != before {
            log.debug("Phase \(String(describing: before), privacy: .public) → \(String(describing: self.session.phase), privacy: .public) on \(String(describing: event), privacy: .public)")
        } else if commands.isEmpty {
            log.debug("Ignored \(String(describing: event), privacy: .public) while \(String(describing: before), privacy: .public)")
        }
        for command in commands {
            run(command)
        }
    }

    private func run(_ command: CaptureCommand) {
        switch command {
        case .startCapture:
            startCapture()
        case .showOverlay:
            showOverlay()
        case .closeOverlay:
            overlay?.close()
            overlay = nil
            if selection == nil {
                frame = nil
            }
        case .copyAndPreview:
            copySelection()
            send(.previewDismissed)
        case .reportFailure:
            if let failure {
                onFailure(failure)
            }
            failure = nil
        case .dismissPreview, .openEditor:
            break
        }
    }

    private func startCapture() {
        let point = NSEvent.mouseLocation
        Task { [weak self] in
            guard let self else { return }
            do {
                self.frame = try await self.capturer.captureDisplay(containing: point)
                self.send(.frameReady)
            } catch {
                self.failure = (error as? CaptureError) ?? .failed(error.localizedDescription)
                self.log.error("Capture failed: \(String(describing: self.failure), privacy: .public)")
                self.send(.captureFailed)
            }
        }
    }

    private func showOverlay() {
        guard let frame else {
            send(.selectionCancelled)
            return
        }
        let current = settings().clamped()
        let overlay = OverlayController(frame: frame, background: current.background, frost: current.frost) { [weak self] result in
            guard let self else { return }
            switch result {
            case .cancelled:
                self.send(.selectionCancelled)
            case .selected(let rect):
                self.selection = rect
                self.send(.selectionMade)
            }
        }
        self.overlay = overlay
        overlay.show()
        log.info("Shortcut to overlay in \(Self.milliseconds(since: self.pressedAt), privacy: .public) ms")
    }

    private func copySelection() {
        defer {
            frame = nil
            selection = nil
        }
        guard let frame, let selection, let image = Crop.image(frame, selection: selection) else {
            log.error("Nothing to copy: the selection is outside the captured frame")
            return
        }
        let started = Date()
        guard let png = ImageEncoder.png(image) else {
            log.error("PNG encoding failed")
            return
        }
        let ok = PasteboardWriter.copy(png: png)
        log.info("Copied \(image.width, privacy: .public)×\(image.height, privacy: .public) px, \(png.count / 1024, privacy: .public) KB in \(Self.milliseconds(since: started), privacy: .public) ms, ok \(ok, privacy: .public)")
    }

    private static func milliseconds(since date: Date) -> Int {
        Int(Date().timeIntervalSince(date) * 1000)
    }
}
