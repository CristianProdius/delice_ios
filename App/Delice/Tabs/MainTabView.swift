import SwiftUI
import DesignSystem
import AppCore

struct MainTabView: View {
    @State private var selectedTab: Tab = .learning

    enum Tab: Hashable {
        case learning, shop, catalog, chat, profile
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selectedTab {
                case .learning:
                    LearningTab(
                        switchToCatalog: { selectedTab = .catalog },
                        switchToChat: { selectedTab = .chat }
                    )
                case .shop:    ShopTab()
                case .catalog: CatalogTab()
                case .chat:    ChatTab()
                case .profile: ProfileTab()
                }
            }
            .safeAreaInset(edge: .bottom) {
                Color.clear.frame(height: 60)
            }

            FlatTabBar(selectedTab: $selectedTab)
        }
    }
}
