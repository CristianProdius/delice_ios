import SwiftUI
import DesignSystem

struct DashboardHeader: View {
    let firstName: String?
    var onNotificationTap: () -> Void = {}

    var body: some View {
        PageHeader(title: greeting, subtitle: subtitle) {
            HeaderIconButton(
                systemName: "bell.fill",
                accessibilityLabel: String(localized: "dashboard.notifications",
                                            defaultValue: "Notifications"),
                action: onNotificationTap
            )
        }
    }

    private var greeting: String {
        let name = firstName?.trimmingCharacters(in: .whitespaces) ?? ""
        if name.isEmpty {
            return String(localized: "dashboard.helloFriend", defaultValue: "Hello, friend")
        }
        return String(localized: "dashboard.helloName", defaultValue: "Hello, \(name)")
    }

    private var subtitle: String {
        String(localized: "dashboard.subPrompt",
               defaultValue: "What would you like to learn today?")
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
