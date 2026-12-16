import AppKit
import Testing
@testable import Editor

@Suite struct TextEntryKeysTests {
    @Test func enterCommitsShiftEnterAddsALine() {
        #expect(TextEntryKeys.action(for: #selector(NSResponder.insertNewline(_:)), shift: false) == .commit)
        #expect(TextEntryKeys.action(for: #selector(NSResponder.insertNewline(_:)), shift: true) == .newline)
        #expect(TextEntryKeys.action(for: #selector(NSResponder.insertNewlineIgnoringFieldEditor(_:)), shift: false) == .newline)
    }

    @Test func escapeCancels() {
        #expect(TextEntryKeys.action(for: #selector(NSResponder.cancelOperation(_:)), shift: false) == .cancel)
        #expect(TextEntryKeys.action(for: #selector(NSTextView.complete(_:)), shift: false) == .cancel)
        #expect(TextEntryKeys.action(for: #selector(NSResponder.insertTab(_:)), shift: false) == .ignore)
        #expect(TextEntryKeys.action(for: #selector(NSResponder.insertBacktab(_:)), shift: true) == .ignore)
        #expect(TextEntryKeys.action(for: #selector(NSResponder.moveLeft(_:)), shift: false) == .pass)
    }
}
