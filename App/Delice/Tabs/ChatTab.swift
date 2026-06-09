import SwiftUI
import AIAssistantFeature

struct ChatTab: View {
    @State private var viewModel = AIChatViewModel(service: MockAIService())

    var body: some View {
        NavigationStack {
            AIChatView(viewModel: viewModel)
        }
    }
}
