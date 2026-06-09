import SwiftUI
import DesignSystem

struct FlatTabBar: View {
    @Binding var selectedTab: MainTabView.Tab

    var body: some View {
        VStack(spacing: 0) {
            Rectangle()
                .fill(DeliceColors.foreground.opacity(0.08))
                .frame(height: 0.5)

            HStack(spacing: 0) {
                tabButton(.learning,
                          icon: "graduationcap.fill",
                          label: String(localized: "tab.learning", defaultValue: "Learning"))
                tabButton(.shop,
                          icon: "bag.fill",
                          label: String(localized: "tab.shop", defaultValue: "Shop"))
                tabButton(.catalog,
                          icon: "book.fill",
                          label: String(localized: "tab.catalog", defaultValue: "School"))
                tabButton(.chat,
                          icon: "sparkles",
                          label: String(localized: "tab.chat", defaultValue: "Chat"))
                tabButton(.profile,
                          icon: "person.crop.circle.fill",
                          label: String(localized: "tab.profile", defaultValue: "Profile"))
            }
            .padding(.top, 8)
            .padding(.horizontal, 4)
            .background(.regularMaterial)
        }
    }

    @ViewBuilder
    private func tabButton(_ tab: MainTabView.Tab, icon: String, label: String) -> some View {
        let isSelected = selectedTab == tab
        Button {
            withAnimation(.easeOut(duration: 0.15)) { selectedTab = tab }
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 19, weight: .medium))
                    .symbolRenderingMode(.hierarchical)
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
                Circle()
                    .fill(isSelected ? DeliceColors.brandAccent : Color.clear)
                    .frame(width: 4, height: 4)
                    .padding(.top, 1)
            }
            .foregroundStyle(isSelected ? DeliceColors.brandPrimaryText : DeliceColors.mutedFG)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
