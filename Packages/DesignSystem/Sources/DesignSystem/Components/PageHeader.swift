import SwiftUI

/// Compact page header used across all primary tabs.
/// Layout: avatar (left) + title + subtitle column + trailing actions.
/// Title and subtitle are kept short and aligned. Trailing slot accepts any number of
/// circular icon buttons (notification bell, cart, search, etc).
public struct PageHeader<Trailing: View>: View {
    public let title: String
    public let subtitle: String
    public let avatarInitials: String?
    public let avatarImageURL: URL?
    public let trailing: Trailing

    public init(title: String,
                subtitle: String,
                avatarInitials: String? = nil,
                avatarImageURL: URL? = nil,
                @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.avatarInitials = avatarInitials
        self.avatarImageURL = avatarImageURL
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(spacing: DeliceSpacing.sm + 2) {
            DefaultAvatar(size: 34, imageURL: avatarImageURL, initials: avatarInitials)
                .accessibilityLabel(Text(appString(localized: "header.avatar",
                                                  defaultValue: "Your profile")))

            VStack(alignment: .leading, spacing: 1) {
                Text(title)
                    .font(DeliceTypography.displayBold(size: 17))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
                Text(subtitle)
                    .font(DeliceTypography.body(size: 11))
                    .foregroundStyle(DeliceColors.secondaryFG)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }

            Spacer(minLength: DeliceSpacing.sm)

            HStack(spacing: 10) {
                trailing
            }
        }
    }
}

public extension PageHeader where Trailing == EmptyView {
    init(title: String,
         subtitle: String,
         avatarInitials: String? = nil,
         avatarImageURL: URL? = nil) {
        self.init(title: title,
                  subtitle: subtitle,
                  avatarInitials: avatarInitials,
                  avatarImageURL: avatarImageURL) { EmptyView() }
    }
}

/// Standard circular header button — used inside the PageHeader trailing slot.
public struct HeaderIconButton: View {
    public let systemName: String
    public let badgeCount: Int
    public let accessibilityLabel: String
    public let action: () -> Void

    public init(systemName: String,
                badgeCount: Int = 0,
                accessibilityLabel: String,
                action: @escaping () -> Void) {
        self.systemName = systemName
        self.badgeCount = badgeCount
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                Image(systemName: systemName)
                    .font(DeliceTypography.bodyMedium(size: 14))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(DeliceColors.cardSurface))
                    .overlay(
                        Circle().strokeBorder(DeliceColors.brandAccent.opacity(0.18), lineWidth: 1)
                    )
                if badgeCount > 0 {
                    Text("\(min(badgeCount, 99))")
                        .font(DeliceTypography.bodySemibold(size: 9))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 4)
                        .frame(minWidth: 14, minHeight: 14)
                        .background(Circle().fill(DeliceColors.destructive))
                        .offset(x: 4, y: -4)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(minWidth: 44, minHeight: 44)   // 44pt HIG touch target; glyph stays 34pt
        .contentShape(Rectangle())
        .accessibilityLabel(Text(accessibilityLabel))
    }
}
