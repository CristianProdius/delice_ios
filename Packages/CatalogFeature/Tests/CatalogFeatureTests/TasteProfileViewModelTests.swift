import XCTest
import Networking
@testable import CatalogFeature

final class TasteProfileViewModelTests: XCTestCase {
    @MainActor
    func testLoadsRecommendationsFromSignatureEndpoint() async {
        let viewModel = TasteProfileViewModel(api: MockAPIClient(), locale: "ro")
        viewModel.goal = .learn
        viewModel.skillLevel = .beginner
        viewModel.toggleFlavor(.dark)
        viewModel.toggleFlavor(.fruit)
        viewModel.allergensText = "milk, peanuts"

        await viewModel.loadRecommendations()

        XCTAssertFalse(viewModel.isLoading)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.recommendations.count, 2)
        XCTAssertEqual(viewModel.recommendations.first?.kind, .course)
    }

    @MainActor
    func testIgnoresSubmitUntilFlavorIsSelected() async {
        let viewModel = TasteProfileViewModel(api: MockAPIClient(), locale: "en")

        await viewModel.loadRecommendations()

        XCTAssertEqual(viewModel.errorMessage, "Choose at least one flavor note.")
        XCTAssertTrue(viewModel.recommendations.isEmpty)
    }
}
