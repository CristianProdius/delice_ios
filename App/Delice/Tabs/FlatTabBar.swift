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
                          label: appString(localized: "tab.learning", defaultValue: "Learning"))
                tabButton(.shop,
                          icon: "bag.fill",
                          label: appString(localized: "tab.shop", defaultValue: "Shop"))
                tabButton(.catalog,
                          icon: "book.fill",
                          label: appString(localized: "tab.catalog", defaultValue: "School"))
                tabButton(.chat,
                          icon: "sparkles",
                          label: appString(localized: "tab.chat", defaultValue: "Chat"))
                tabButton(.profile,
                          icon: "person.crop.circle.fill",
                          label: appString(localized: "tab.profile", defaultValue: "Profile"))
            }
            .padding(.top, DeliceSpacing.sm)
            .padding(.horizontal, DeliceSpacing.xs)
            .background(DeliceColors.cardSurface)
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
                    .font(DeliceTypography.bodyMedium(size: 18))
                    .symbolRenderingMode(.hierarchical)
                Text(label)
                    .font(DeliceTypography.bodyMedium(size: 11))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Circle()
                    .fill(isSelected ? DeliceColors.brandAccent : Color.clear)
                    .frame(width: 4, height: 4)
                    .padding(.top, 1)
            }
            .foregroundStyle(isSelected ? DeliceColors.brandPrimaryText : DeliceColors.mutedFG)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 44)
            .padding(.vertical, DeliceSpacing.xs)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}
