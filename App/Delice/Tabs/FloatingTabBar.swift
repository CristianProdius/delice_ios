import SwiftUI
import DesignSystem

struct FloatingTabBar: View {
    @Binding var selectedTab: MainTabView.Tab
    var onAITap: () -> Void

    var body: some View {
        ZStack {
            // The pill bar
            HStack(spacing: 0) {
                tabButton(.learning, icon: "graduationcap.fill",
                          label: String(localized: "tab.learning", defaultValue: "Learning"))
                tabButton(.shop, icon: "bag.fill",
                          label: String(localized: "tab.shop", defaultValue: "Shop"))

                // Spacer for the floating center button
                Color.clear.frame(width: 64)

                tabButton(.catalog, icon: "book.fill",
                          label: String(localized: "tab.catalog", defaultValue: "School"))
                tabButton(.profile, icon: "person.crop.circle.fill",
                          label: String(localized: "tab.profile", defaultValue: "Profile"))
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 10)
            .frame(height: 64)
            .background(
                Capsule()
                    .fill(DeliceColors.brandPrimary)
                    .shadow(color: Color.black.opacity(0.18), radius: 18, x: 0, y: 8)
            )

            // Floating AI button, elevated above the bar
            aiButton
                .offset(y: -14)
        }
    }

    @ViewBuilder
    private func tabButton(_ tab: MainTabView.Tab, icon: String, label: String) -> some View {
        let isSelected = selectedTab == tab
        Button {
            withAnimation(.easeOut(duration: 0.18)) { selectedTab = tab }
        } label: {
            VStack(spacing: 2) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .medium))
                Text(label)
                    .font(.system(size: 10, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(isSelected ? Color.white : Color.white.opacity(0.6))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .background(
                isSelected
                ? AnyView(Capsule().fill(Color.white.opacity(0.14)))
                : AnyView(Color.clear)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    @ViewBuilder
    private var aiButton: some View {
        Button(action: onAITap) {
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [DeliceColors.amberGradientStart, DeliceColors.amberGradientEnd],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 60, height: 60)
                    .shadow(color: DeliceColors.amberGradientEnd.opacity(0.55), radius: 16, x: 0, y: 6)
                    .overlay(
                        Circle().strokeBorder(.white.opacity(0.35), lineWidth: 2)
                    )

                Image(systemName: "sparkles")
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(DeliceColors.brandPrimary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(String(localized: "tab.ai", defaultValue: "Délice AI")))
    }
}
