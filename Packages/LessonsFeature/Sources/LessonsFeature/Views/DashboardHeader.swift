import SwiftUI
import DesignSystem

struct DashboardHeader: View {
    let firstName: String?
    let initials: String?
    let imageURL: URL?
    var onNotificationTap: () -> Void = {}

    init(firstName: String?,
         initials: String? = nil,
         imageURL: URL? = nil,
         onNotificationTap: @escaping () -> Void = {}) {
        self.firstName = firstName
        self.initials = initials
        self.imageURL = imageURL
        self.onNotificationTap = onNotificationTap
    }

    var body: some View {
        PageHeader(
            title: greeting,
            subtitle: subtitle,
            avatarInitials: initials,
            avatarImageURL: imageURL
        ) {
            HeaderIconButton(
                systemName: "bell.fill",
                accessibilityLabel: appString(localized: "dashboard.notifications",
                                            defaultValue: "Notifications"),
                action: onNotificationTap
            )
        }
    }

    private var greeting: String {
        let name = firstName?.trimmingCharacters(in: .whitespaces) ?? ""
        if name.isEmpty {
            return appString(localized: "dashboard.helloFriend", defaultValue: "Hello, friend")
        }
        return appString(localized: "dashboard.helloName", defaultValue: "Hello, \(name)")
    }

    private var subtitle: String {
        appString(localized: "dashboard.subPrompt",
               defaultValue: "What would you like to learn today?")
    }
}

#Preview {
    VStack(spacing: 24) {
        DashboardHeader(firstName: "Maria", initials: "MI")
        DashboardHeader(firstName: nil, initials: nil)
    }
    .padding()
    .background(DeliceColors.background)
}
