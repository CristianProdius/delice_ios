import SwiftUI
import DesignSystem

struct AppRoot: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 140)
                    .frame(maxWidth: .infinity)

                Text("Délice")
                    .font(DeliceTypography.displayBold(size: 40))
                    .foregroundStyle(DeliceColors.brandPrimary)

                Text("Chocolate school — coming soon.")
                    .font(DeliceTypography.body(size: 17))
                    .foregroundStyle(DeliceColors.secondaryFG)

                DeliceCard {
                    VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                        Text("Welcome")
                            .font(DeliceTypography.displayBold(size: 22))
                        Text("Design system is wired up.")
                            .font(DeliceTypography.body())
                            .foregroundStyle(DeliceColors.secondaryFG)
                        ProgressRing(progress: 0.65)
                    }
                }

                Button("Primary action") {}
                    .buttonStyle(DeliceButtonStyle.primary)
                Button("Secondary") {}
                    .buttonStyle(DeliceButtonStyle.secondary)
                Button("Ghost") {}
                    .buttonStyle(DeliceButtonStyle.ghost)
            }
            .padding(DeliceSpacing.lg)
        }
        .background(DeliceColors.background)
    }
}

#Preview {
    AppRoot()
}
