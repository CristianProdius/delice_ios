import SwiftUI
import AIAssistantFeature
import Networking

struct ChatTab: View {
    @State private var viewModel: AIChatViewModel

    init(context: AIContext = .dashboard, locale: String = "en") {
        _viewModel = State(initialValue: AIChatViewModel(
            service: APIAIService(
                api: Container.shared.app.api,
                context: context,
                locale: locale
            ),
            promptService: AIPromptService(api: Container.shared.app.api),
            context: context,
            locale: locale
        ))
    }

    var body: some View {
        NavigationStack {
            AIChatView(viewModel: viewModel)
        }
    }
}
