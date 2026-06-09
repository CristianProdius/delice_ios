import SwiftUI
import DesignSystem

struct AuthBrandHeader: View {
    let subtitle: String
    var body: some View {
        VStack(spacing: DeliceSpacing.md) {
            Text("Délice")
                .font(DeliceTypography.displayBold(size: 44))
                .foregroundStyle(DeliceColors.brandPrimary)
            Text(subtitle)
                .font(DeliceTypography.body(size: 15))
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
        }
    }
}
