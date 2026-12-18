import Foundation

/// A relaunch starts a second copy of Clipt with the old copy's process id;
/// the new copy waits for the old one to quit before it takes the shortcut and
/// the menu bar icon.
public enum Relaunch {
    public static let flag = "--relaunched-from"

    public static func arguments(replacing pid: Int32) -> [String] {
        [flag, String(pid)]
    }

    public static func previousPID(in arguments: [String]) -> Int32? {
        guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1) else { return nil }
        return Int32(arguments[index + 1])
    }
}
