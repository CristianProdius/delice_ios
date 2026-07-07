import SwiftUI
import DesignSystem

struct GoogleSignInButton: View {
    enum Variant { case full, compact }

    var variant: Variant = .full
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: variant == .compact ? 8 : 12) {
                GoogleGImage(size: 18)
                    .accessibilityHidden(true)

                Text(label)
                    .font(DeliceTypography.bodySemibold(size: 15))
                    .foregroundStyle(Color(white: 0.15))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: DeliceRadius.lg)
                    .fill(Color.white)
            )
            .overlay(
                RoundedRectangle(cornerRadius: DeliceRadius.lg)
                    .strokeBorder(DeliceColors.foreground.opacity(0.18), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private var label: String {
        switch variant {
        case .full:    appString(localized: "auth.continueGoogle", defaultValue: "Continue with Google")
        case .compact: appString(localized: "auth.google", defaultValue: "Google")
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        GoogleSignInButton { }
        HStack(spacing: 12) {
            GoogleSignInButton(variant: .compact) { }
        }
    }
    .padding()
}
