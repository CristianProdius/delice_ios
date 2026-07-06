import Foundation
import Observation
import Networking

@MainActor
@Observable
public final class TasteProfileViewModel {
    public var goal: TasteProfileGoal = .learn
    public var skillLevel: SkillLevel = .beginner
    public private(set) var selectedFlavors: Set<TasteFlavor> = []
    public var allergensText: String = ""
    public private(set) var recommendations: [TasteRecommendation] = []
    public private(set) var isLoading: Bool = false
    public var errorMessage: String?

    private let api: APIClientProtocol
    private let locale: String

    public init(api: APIClientProtocol, locale: String) {
        self.api = api
        self.locale = locale
    }

    public func toggleFlavor(_ flavor: TasteFlavor) {
        if selectedFlavors.contains(flavor) {
            selectedFlavors.remove(flavor)
        } else {
            selectedFlavors.insert(flavor)
        }
    }

    public func loadRecommendations() async {
        guard !selectedFlavors.isEmpty else {
            errorMessage = "Choose at least one flavor note."
            recommendations = []
            return
        }

        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            let request = TasteProfileRequest(
                goal: goal,
                skillLevel: skillLevel,
                flavors: TasteFlavor.allCases.filter { selectedFlavors.contains($0) },
                allergensToAvoid: parsedAllergens,
                locale: locale
            )
            let response: TasteRecommendationsResponse = try await api.send(
                try SignatureEndpoints.tasteRecommendations(request)
            )
            recommendations = response.recommendations
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? "Failed to load recommendations."
        }
    }

    private var parsedAllergens: [String]? {
        let values = allergensText
            .split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }
        return values.isEmpty ? nil : values
    }
}
