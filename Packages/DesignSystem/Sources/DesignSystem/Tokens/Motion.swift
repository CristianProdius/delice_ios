import SwiftUI

public enum DeliceMotion: Sendable {
    /// Standard interaction feedback (200ms cap per UI guidelines).
    public static let standard: Animation = .easeOut(duration: 0.2)

    /// Fast interaction feedback for press states, focus changes (≤120ms).
    public static let fast: Animation = .easeOut(duration: 0.12)

    /// Used for transitions between top-level screens (auth ↔ home).
    public static let screen: Animation = .easeOut(duration: 0.25)
}
