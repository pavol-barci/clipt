import AppKit

enum TextEntryAction: Equatable {
    case commit
    case newline
    case cancel
    case ignore
    case pass
}

enum TextEntryKeys {
    static func action(for selector: Selector, shift: Bool) -> TextEntryAction {
        switch selector {
        case #selector(NSResponder.insertNewline(_:)):
            return shift ? .newline : .commit
        case #selector(NSResponder.insertNewlineIgnoringFieldEditor(_:)):
            return .newline
        case #selector(NSResponder.cancelOperation(_:)), #selector(NSTextView.complete(_:)):
            return .cancel
        case #selector(NSResponder.insertTab(_:)), #selector(NSResponder.insertBacktab(_:)):
            return .ignore
        default:
            return .pass
        }
    }
}
