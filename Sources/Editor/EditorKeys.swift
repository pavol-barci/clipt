import CliptCore

public enum EditorCommand: Equatable, Sendable {
    case copy
    case close
    case undo
    case redo
    case escape
    case selectTool(Character)
    case selectWidth(Int)
    case takeHoverColor
    case share
    case save
    case ignore
}

public enum EditorKeys {
    public static func allowsWhileEditing(_ command: EditorCommand) -> Bool {
        command == .escape || command == .close
    }

    public static func resolveEscape(_ action: EscapeAction) -> EditorCommand {
        action == .copy ? .copy : .close
    }

    static let escapeKeyCode: UInt16 = 53
    static let tabKeyCode: UInt16 = 48
    static let copyKeyCode: UInt16 = 8
    static let widthKeys: [Character] = ["1", "2", "3", "4", "5", "6"]
    static let widthKeyCodes: [UInt16] = [18, 19, 20, 21, 23, 22]

    static func menuTakesHoverColor(_ command: EditorCommand?, menuOpen: Bool, fromEditorWindow: Bool) -> Bool {
        command == .takeHoverColor && menuOpen && !fromEditorWindow
    }

    public static func command(characters: String, keyCode: UInt16, command: Bool, shift: Bool, option: Bool, control: Bool) -> EditorCommand? {
        if keyCode == escapeKeyCode, !command, !option, !control {
            return .escape
        }
        if keyCode == tabKeyCode, !command, !shift, !option, !control {
            return .takeHoverColor
        }
        if keyCode == tabKeyCode, shift, !command, !option, !control {
            return .ignore
        }
        let key = characters.lowercased()
        if command, option, !shift, !control, keyCode == copyKeyCode || key == "c" {
            return .copy
        }
        if command, !option, !control {
            switch key {
            case "c": return shift ? nil : .copy
            case "w": return shift ? nil : .close
            case "s": return shift ? nil : .save
            case "z": return shift ? .redo : .undo
            default: return nil
            }
        }
        if !command, !option, !control, !shift, let index = widthKeyCodes.firstIndex(of: keyCode) {
            return .selectWidth(index)
        }
        if !command, !option, !control, key.count == 1, let digit = key.first, let index = widthKeys.firstIndex(of: digit) {
            return .selectWidth(index)
        }
        if !command, !option, !control, key.count == 1, let letter = key.first, letter.isLetter {
            return .selectTool(letter)
        }
        return nil
    }
}
