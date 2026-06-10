import SwiftUI
import DesignSystem

struct DashboardHeader: View {
    let firstName: String?
    var onNotificationTap: () -> Void = {}

    var body: some View {
        HStack(spacing: DeliceSpacing.sm + 2) {
            avatar

            VStack(alignment: .leading, spacing: 1) {
                Text(greeting)
                    .font(DeliceTypography.displayBold(size: 17))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .lineLimit(1)
                Text(String(localized: "dashboard.subPrompt",
                            defaultValue: "What would you like to learn today?"))
                    .font(DeliceTypography.body(size: 11))
                    .foregroundStyle(DeliceColors.secondaryFG)
                    .lineLimit(1)
            }

            Spacer(minLength: DeliceSpacing.sm)

            Button(action: onNotificationTap) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(DeliceColors.cardSurface))
                    .overlay(
                        Circle().strokeBorder(DeliceColors.brandAccent.opacity(0.18), lineWidth: 1)
                    )
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(String(localized: "dashboard.notifications",
                                            defaultValue: "Notifications")))
        }
    }

    private var avatar: some View {
        // Default placeholder portrait. Swap for AsyncImage(session.user.image)
        // with this as the fallback when real user avatar URLs land.
        DefaultAvatar(size: 34)
            .accessibilityLabel(Text(String(localized: "dashboard.avatar",
                                             defaultValue: "Your profile")))
    }

    private var greeting: String {
        let name = firstName?.trimmingCharacters(in: .whitespaces) ?? ""
        if name.isEmpty {
            return String(localized: "dashboard.helloFriend",
                          defaultValue: "Hello, friend")
        }
        return String(localized: "dashboard.helloName",
                      defaultValue: "Hello, \(name)")
    }

    private var initials: String {
        let name = firstName?.trimmingCharacters(in: .whitespaces) ?? ""
        guard let first = name.first else { return "?" }
        return String(first).uppercased()
    }
}

#Preview {
    VStack(spacing: 24) {
        DashboardHeader(firstName: "Maria")
        DashboardHeader(firstName: nil)
    }
    .padding()
    .background(DeliceColors.background)
}
