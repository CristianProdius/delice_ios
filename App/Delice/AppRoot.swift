import SwiftUI
import DesignSystem
import AppCore
import AuthFeature

struct AppRoot: View {
    @State private var container = AppContainer(environment: .local)

    var body: some View {
        Group {
            if container.session.isAuthenticated {
                authenticatedHome
            } else {
                AuthRootView(api: container.api, session: container.session)
            }
        }
        .animation(.easeOut(duration: 0.25), value: container.session.isAuthenticated)
    }

    private var authenticatedHome: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                Image("Logo")
                    .resizable().scaledToFit()
                    .frame(maxHeight: 100).frame(maxWidth: .infinity)

                Text("Welcome, \(container.session.user?.firstName ?? "friend")")
                    .font(DeliceTypography.displayBold(size: 28))
                    .foregroundStyle(DeliceColors.brandPrimary)

                DeliceCard {
                    VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                        Text("Signed in as")
                            .font(DeliceTypography.body(size: 13))
                            .foregroundStyle(DeliceColors.mutedFG)
                        Text(container.session.user?.email ?? "")
                            .font(DeliceTypography.bodyMedium())
                        Text("Catalog, lessons, and profile coming in Phases 6–9.")
                            .font(DeliceTypography.body(size: 14))
                            .foregroundStyle(DeliceColors.secondaryFG)
                            .padding(.top, DeliceSpacing.sm)
                    }
                }

                Button("Sign out") {
                    Task { await container.session.clear() }
                }
                .buttonStyle(DeliceButtonStyle.destructive)
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
    }
}

#Preview {
    AppRoot()
}
