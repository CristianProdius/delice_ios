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
    public init() {}

    private let items: [NotificationItem] = [
        NotificationItem(icon: "doc.richtext.fill",
                         title: String(localized: "notif.newBlog", defaultValue: "New article"),
                         body: "Single-origin Madagascar — what makes it taste like sunshine.",
                         relativeTime: "2h", unread: true),
        NotificationItem(icon: "graduationcap.fill",
                         title: String(localized: "notif.courseUpdate", defaultValue: "New lesson available"),
                         body: "Bean to Bar Fundamentals — Chapter 3, Lesson 1 just dropped.",
                         relativeTime: "5h", unread: true),
        NotificationItem(icon: "sparkles",
                         title: String(localized: "notif.aiTip", defaultValue: "Délice AI suggestion"),
                         body: "Try pairing 70% dark with Moldovan sour cherries.",
                         relativeTime: "1d", unread: false),
        NotificationItem(icon: "bag.fill",
                         title: String(localized: "notif.shopRestock", defaultValue: "Back in stock"),
                         body: "Salted Caramel Bonbons (12pc) are available again.",
                         relativeTime: "2d", unread: false),
        NotificationItem(icon: "checkmark.seal.fill",
                         title: String(localized: "notif.quizPassed", defaultValue: "Quiz passed"),
                         body: "Knowledge check passed in 'Tempering theory' — 100%.",
                         relativeTime: "3d", unread: false)
    ]

    public var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(spacing: DeliceSpacing.sm) {
                    ForEach(items) { item in
                        row(item)
                    }
                }
                .padding(DeliceSpacing.lg)
            }
            .background(DeliceColors.background.ignoresSafeArea())
            .navigationTitle(String(localized: "notif.title", defaultValue: "Notifications"))
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }

    @ViewBuilder
    private func row(_ item: NotificationItem) -> some View {
        HStack(alignment: .top, spacing: DeliceSpacing.md) {
            ZStack {
                Circle()
                    .fill(DeliceColors.brandAccent.opacity(0.2))
                    .frame(width: 40, height: 40)
                Image(systemName: item.icon)
                    .font(.system(size: 15, weight: .medium))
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
