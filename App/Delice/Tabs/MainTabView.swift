import SwiftUI
import DesignSystem
import AppCore
import AIAssistantFeature

struct MainTabView: View {
    @State private var selectedTab: Tab = .learning
    @State private var showAIChat: Bool = false

    enum Tab: Hashable {
        case learning, shop, catalog, profile
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            // Main content
            Group {
                switch selectedTab {
                case .learning: LearningTab(switchToCatalog: { selectedTab = .catalog })
                case .shop:     ShopTab()
                case .catalog:  CatalogTab()
                case .profile:  ProfileTab()
                }
            }
            .safeAreaInset(edge: .bottom) {
                // Reserve space so content doesn't hide behind the floating bar.
                Color.clear.frame(height: 70)
            }

            FloatingTabBar(
                selectedTab: $selectedTab,
                onAITap: { showAIChat = true }
            )
            .padding(.horizontal, DeliceSpacing.lg)
            .padding(.bottom, 8)
        }
        .sheet(isPresented: $showAIChat) {
            NavigationStack {
                AIChatView(viewModel: AIChatViewModel(service: MockAIService()))
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button {
                                showAIChat = false
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.system(size: 22))
                                    .foregroundStyle(DeliceColors.mutedFG)
                                    .accessibilityLabel(Text("Close"))
                            }
                        }
                    }
            }
            .presentationDetents([.large])
            .presentationDragIndicator(.visible)
        }
    }
}
