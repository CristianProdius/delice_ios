import SwiftUI
import DesignSystem
import AppCore
import Networking

struct MainTabView: View {
    @State private var selectedTab: Tab = .learning
    @State private var pendingDeepLink: AppDeepLink?
    @State private var chatContext: AIContext = .dashboard
    @Environment(LocaleStore.self) private var locale

    enum Tab: Hashable {
        case learning, shop, catalog, chat, profile
    }

    var body: some View {
        Group {
            switch selectedTab {
            case .learning:
                LearningTab(
                    pendingDeepLink: $pendingDeepLink,
                    switchToCatalog: { selectedTab = .catalog },
                    switchToChat: { openChat(.dashboard) }
                )
            case .shop:
                ShopTab(
                    pendingDeepLink: $pendingDeepLink,
                    switchToChat: openChat
                )
            case .catalog:
                CatalogTab(
                    pendingDeepLink: $pendingDeepLink,
                    openDeepLink: route,
                    switchToChat: openChat
                )
            case .chat:
                ChatTab(context: chatContext, locale: locale.current.rawValue)
                    .id(chatContextKey)
            case .profile: ProfileTab()
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            FlatTabBar(selectedTab: $selectedTab)
        }
        .onOpenURL { url in
            if let deepLink = AppDeepLink(url: url) {
                route(deepLink)
            }
        }
    }

    private var chatContextKey: String {
        switch chatContext {
        case .dashboard: return "dashboard"
        case .catalog: return "catalog"
        case .course(let slug): return "course:\(slug)"
        case .lesson(let courseSlug, let lessonId): return "lesson:\(courseSlug):\(lessonId)"
        case .shop: return "shop"
        case .product(let slug): return "product:\(slug)"
        case .cart(let slugs): return "cart:\(slugs.joined(separator: ","))"
        }
    }

    private func route(_ deepLink: AppDeepLink) {
        pendingDeepLink = deepLink
        switch deepLink {
        case .course:
            selectedTab = .catalog
        case .product, .cart:
            selectedTab = .shop
        case .lesson:
            selectedTab = .learning
        }
    }

    private func openChat(_ context: AIContext) {
        chatContext = context
        selectedTab = .chat
    }
}
