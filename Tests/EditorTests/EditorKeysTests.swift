import CliptCore
import Testing
@testable import Editor

@Suite struct EditorKeysTests {
    @Test func keys() {
        #expect(EditorKeys.command(characters: "c", keyCode: 8, command: true, shift: false, option: false, control: false) == .copy)
        #expect(EditorKeys.command(characters: "w", keyCode: 13, command: true, shift: false, option: false, control: false) == .close)
        #expect(EditorKeys.command(characters: "z", keyCode: 6, command: true, shift: false, option: false, control: false) == .undo)
        #expect(EditorKeys.command(characters: "z", keyCode: 6, command: true, shift: true, option: false, control: false) == .redo)
        #expect(EditorKeys.command(characters: "\u{1b}", keyCode: 53, command: false, shift: false, option: false, control: false) == .escape)
        #expect(EditorKeys.command(characters: "B", keyCode: 11, command: false, shift: true, option: false, control: false) == .selectTool("b"))
        #expect(EditorKeys.command(characters: "q", keyCode: 12, command: true, shift: false, option: false, control: false) == nil)
        #expect(EditorKeys.command(characters: "c", keyCode: 8, command: true, shift: false, option: true, control: false) == .copy)
        #expect(EditorKeys.command(characters: "ç", keyCode: 8, command: true, shift: false, option: true, control: false) == .copy)
        #expect(EditorKeys.command(characters: "w", keyCode: 13, command: true, shift: false, option: true, control: false) == nil)
    }

    @Test func shiftTabIsSwallowed() {
        #expect(EditorKeys.command(characters: "\u{19}", keyCode: 48, command: false, shift: true, option: false, control: false) == .ignore)
        #expect(EditorKeys.command(characters: "\t", keyCode: 48, command: false, shift: false, option: false, control: false) == .takeHoverColor)
    }

    @Test func tabInAnOpenMenuTakesTheHoverColour() {
        #expect(EditorKeys.menuTakesHoverColor(.takeHoverColor, menuOpen: true, fromEditorWindow: false))
        #expect(!EditorKeys.menuTakesHoverColor(.takeHoverColor, menuOpen: false, fromEditorWindow: false))
        #expect(!EditorKeys.menuTakesHoverColor(.takeHoverColor, menuOpen: true, fromEditorWindow: true))
        #expect(!EditorKeys.menuTakesHoverColor(.ignore, menuOpen: true, fromEditorWindow: false))
        #expect(!EditorKeys.menuTakesHoverColor(nil, menuOpen: true, fromEditorWindow: false))
    }

    @Test func escapeFollowsTheSetting() {
        #expect(EditorKeys.resolveEscape(.discard) == .close)
        #expect(EditorKeys.resolveEscape(.copy) == .copy)
    }

    @Test func closeNeverCopies() {
        #expect(EditorKeys.command(characters: "w", keyCode: 13, command: true, shift: false, option: false, control: false) != .copy)
    }

    @Test func digitsPickWidths() {
        #expect(EditorKeys.command(characters: "1", keyCode: 18, command: false, shift: false, option: false, control: false) == .selectWidth(0))
        #expect(EditorKeys.command(characters: "3", keyCode: 20, command: false, shift: false, option: false, control: false) == .selectWidth(2))
        #expect(EditorKeys.command(characters: "6", keyCode: 22, command: false, shift: false, option: false, control: false) == .selectWidth(5))
        #expect(EditorKeys.command(characters: "ľ", keyCode: 19, command: false, shift: false, option: false, control: false) == .selectWidth(1))
        #expect(EditorKeys.command(characters: "ž", keyCode: 22, command: false, shift: false, option: false, control: false) == .selectWidth(5))
        #expect(EditorKeys.command(characters: "7", keyCode: 26, command: false, shift: false, option: false, control: false) == nil)
        #expect(EditorKeys.command(characters: "3", keyCode: 20, command: true, shift: false, option: false, control: false) == nil)
    }

    @Test func tabTakesTheHoveredColour() {
        #expect(EditorKeys.command(characters: "\t", keyCode: 48, command: false, shift: false, option: false, control: false) == .takeHoverColor)
        #expect(EditorKeys.command(characters: "\t", keyCode: 48, command: true, shift: false, option: false, control: false) == nil)
    }

    @Test func commandSSaves() {
        #expect(EditorKeys.command(characters: "s", keyCode: 1, command: true, shift: false, option: false, control: false) == .save)
        #expect(EditorKeys.command(characters: "s", keyCode: 1, command: true, shift: true, option: false, control: false) == nil)
    }

    @Test func allowsWhileEditing() {
        #expect(EditorKeys.allowsWhileEditing(.escape))
        #expect(EditorKeys.allowsWhileEditing(.close))
        for command: EditorCommand in [.copy, .save, .share, .undo, .redo, .selectTool("b"), .selectWidth(0), .takeHoverColor] {
            #expect(!EditorKeys.allowsWhileEditing(command))
        }
    }
}
