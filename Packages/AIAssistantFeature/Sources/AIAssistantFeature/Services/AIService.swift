import Foundation

public protocol AIServicing: Sendable {
    /// Send a user message and receive an assistant reply.
    /// Real implementation will stream from a backend endpoint; for now MockAIService returns canned text.
    func send(message: String, history: [AIChatMessage]) async throws -> String
}

public final class MockAIService: AIServicing, @unchecked Sendable {
    public init() {}

    private static let cannedResponses: [String] = [
        "Dark chocolate at 70% cocoa is best tempered around 31–32 °C — that's the sweet spot for a glossy snap.",
        "For a single-origin tasting, start with the Madagascar bar (bright, citrus). Move to Ecuador (floral), then Venezuela (deep, nutty).",
        "A classic ganache is 2:1 chocolate to cream by weight. For a soft filling, 1:1. For sculpting, 3:1.",
        "Cacao beans are fermented for 5–7 days before drying. Fermentation develops the precursor compounds for flavor.",
        "Try pairing 70% dark with Moldovan sour cherries — the acidity cuts through the richness beautifully.",
        "Bloom on chocolate (white streaks) means the cocoa butter recrystallized. Still safe to eat, but re-temper to restore the shine."
    ]

    private var index = 0

    public func send(message: String, history: [AIChatMessage]) async throws -> String {
        // Simulate network latency
        try await Task.sleep(nanoseconds: UInt64(0.9 * 1_000_000_000))
        let response = Self.cannedResponses[index % Self.cannedResponses.count]
        index += 1
        return response
    }
}
