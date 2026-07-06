import SwiftUI
import DesignSystem

public struct NotificationItem: Identifiable, Hashable, Sendable {
    public let id = UUID()
    public let icon: String
    public let title: String
    public let body: String
    public let relativeTime: String
    public let unread: Bool

    public init(icon: String, title: String, body: String, relativeTime: String, unread: Bool) {
        self.icon = icon; self.title = title; self.body = body; self.relativeTime = relativeTime; self.unread = unread
    }
}

public struct NotificationsView: View {
    private let items: [NotificationItem]

    public init(items: [NotificationItem] = []) {
        self.items = items
    }

    public var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: DeliceSpacing.sm) {
                            ForEach(items) { item in
                                row(item)
                            }
                        }
                        .padding(DeliceSpacing.lg)
                    }
                }
            }
            .background(DeliceColors.background.ignoresSafeArea())
            .navigationTitle(appString(localized: "notif.title", defaultValue: "Notifications"))
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }

    private var emptyState: some View {
        VStack(spacing: DeliceSpacing.md) {
            Image(systemName: "bell.badge")
                .font(DeliceTypography.displayBold(size: 30))
                .foregroundStyle(DeliceColors.brandAccent)
                .accessibilityHidden(true)
            Text(appString(localized: "notif.emptyTitle", defaultValue: "No notifications yet"))
                .font(DeliceTypography.displayBold(size: 22))
                .foregroundStyle(DeliceColors.brandPrimaryText)
            Text(appString(localized: "notif.emptyBody",
                        defaultValue: "Course updates and shop messages will appear here when they are available."))
                .font(DeliceTypography.body(size: 15))
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
        }
        .padding(DeliceSpacing.xxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func row(_ item: NotificationItem) -> some View {
        HStack(alignment: .top, spacing: DeliceSpacing.md) {
            ZStack {
                Circle()
                    .fill(DeliceColors.brandAccent.opacity(0.2))
                    .frame(width: 40, height: 40)
                Image(systemName: item.icon)
                    .font(DeliceTypography.bodyMedium(size: 15))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
            }

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(item.title)
                        .font(DeliceTypography.bodySemibold(size: 14))
                        .foregroundStyle(DeliceColors.foreground)
                    if item.unread {
                        Circle()
                            .fill(DeliceColors.brandAccent)
                            .frame(width: 6, height: 6)
                    }
                    Spacer()
                    Text(item.relativeTime)
                        .font(DeliceTypography.body(size: 11))
                        .foregroundStyle(DeliceColors.mutedFG)
                        .monospacedDigit()
                }
                Text(item.body)
                    .font(DeliceTypography.body(size: 13))
                    .foregroundStyle(DeliceColors.secondaryFG)
                    .lineLimit(2)
            }
        }
        .padding(DeliceSpacing.md)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .strokeBorder(DeliceColors.foreground.opacity(0.05), lineWidth: 1)
        )
    }
}
