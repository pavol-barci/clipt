import os

public enum Log {
    public static let subsystem = "net.barci.clipt"

    public static func logger(_ category: String) -> Logger {
        Logger(subsystem: subsystem, category: category)
    }
}
