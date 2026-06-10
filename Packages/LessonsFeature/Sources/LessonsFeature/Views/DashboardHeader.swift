import SwiftUI
import DesignSystem

struct DashboardHeader: View {
    let firstName: String?
    var onNotificationTap: () -> Void = {}

    var body: some View {
        HStack(spacing: DeliceSpacing.md) {
            avatar

            VStack(alignment: .leading, spacing: 2) {
                Text(greeting)
                    .font(DeliceTypography.displayBold(size: 22))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .lineLimit(1)
                Text(String(localized: "dashboard.subPrompt",
                            defaultValue: "What would you like to learn today?"))
                    .font(DeliceTypography.body(size: 13))
                    .foregroundStyle(DeliceColors.secondaryFG)
                    .lineLimit(1)
            }

            Spacer(minLength: DeliceSpacing.sm)

            Button(action: onNotificationTap) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .frame(width: 40, height: 40)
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
        ZStack {
            Circle()
                .fill(DeliceColors.brandAccent.opacity(0.25))
            Image(systemName: "person.fill")
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(DeliceColors.brandPrimaryText.opacity(0.85))
                .accessibilityHidden(true)
        }
        .frame(width: 36, height: 36)
        .overlay(
            Circle().strokeBorder(DeliceColors.brandAccent.opacity(0.45), lineWidth: 1)
        )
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
