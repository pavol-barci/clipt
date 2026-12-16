import AppKit
import Testing
@testable import Editor

@Suite struct EditorWindowTests {
    @Test @MainActor func commandsWaitWhileASheetIsUp() {
        #expect(EditorWindow.routesCommands(sheet: nil))
        #expect(!EditorWindow.routesCommands(sheet: NSWindow()))
    }
}
