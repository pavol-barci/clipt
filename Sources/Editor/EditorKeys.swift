import CliptCore

public enum EditorCommand: Equatable, Sendable {
    case copy
    case close
    case undo
    case redo
    case escape
    case selectTool(Character)
}

public enum EditorKeys {
    public static func resolveEscape(_ action: EscapeAction) -> EditorCommand {
        action == .copy ? .copy : .close
    }

    static let escapeKeyCode: UInt16 = 53

    public static func command(characters: String, keyCode: UInt16, command: Bool, shift: Bool, option: Bool, control: Bool) -> EditorCommand? {
        if keyCode == escapeKeyCode, !command, !option, !control {
            return .escape
        }
        let key = characters.lowercased()
        if command, !option, !control {
            switch key {
            case "c": return shift ? nil : .copy
            case "w": return shift ? nil : .close
            case "z": return shift ? .redo : .undo
            default: return nil
            }
        }
        if !command, !option, !control, key.count == 1, let letter = key.first, letter.isLetter {
            return .selectTool(letter)
        }
        return nil
    }
}
