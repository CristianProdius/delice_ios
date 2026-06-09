import Foundation
import OSLog

public enum AppLog {
    public static let auth     = Logger(subsystem: "com.delice", category: "auth")
    public static let net      = Logger(subsystem: "com.delice", category: "net")
    public static let lessons  = Logger(subsystem: "com.delice", category: "lessons")
    public static let general  = Logger(subsystem: "com.delice", category: "general")
}
