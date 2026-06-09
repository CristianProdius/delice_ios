import SwiftUI
import DesignSystem

struct MainTabView: View {
    @State private var selectedTab: Tab = .learning

    enum Tab: Hashable { case learning, shop, catalog, profile }

    var body: some View {
        TabView(selection: $selectedTab) {
            LearningTab(switchToCatalog: { selectedTab = .catalog })
                .tabItem { Label(String(localized: "tab.learning", defaultValue: "Learning"),
                                 systemImage: "graduationcap") }
                .tag(Tab.learning)

            ShopTab()
                .tabItem { Label(String(localized: "tab.shop", defaultValue: "Shop"),
                                 systemImage: "bag") }
                .tag(Tab.shop)

            CatalogTab()
                .tabItem { Label(String(localized: "tab.catalog", defaultValue: "School"),
                                 systemImage: "book") }
                .tag(Tab.catalog)

            ProfileTab()
                .tabItem { Label(String(localized: "tab.profile", defaultValue: "Profile"),
                                 systemImage: "person.crop.circle") }
                .tag(Tab.profile)
        }
        .tint(DeliceColors.brandPrimaryText)
    }
}
