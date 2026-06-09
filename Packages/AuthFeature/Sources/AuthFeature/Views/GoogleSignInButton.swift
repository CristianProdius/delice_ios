import SwiftUI
import DesignSystem

struct GoogleSignInButton: View {
    enum Variant { case full, compact }

    var variant: Variant = .full
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: variant == .compact ? 8 : 12) {
                GoogleGMark()
                    .frame(width: 18, height: 18)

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
        case .full:    String(localized: "auth.continueGoogle", defaultValue: "Continue with Google")
        case .compact: String(localized: "auth.google", defaultValue: "Google")
        }
    }
}

private struct GoogleGMark: View {
    var body: some View {
        Text("G")
            .font(.system(size: 18, weight: .bold, design: .rounded))
            .foregroundStyle(
                AngularGradient(
                    gradient: Gradient(colors: [
                        Color(red: 0.26, green: 0.52, blue: 0.96),
                        Color(red: 0.20, green: 0.66, blue: 0.33),
                        Color(red: 0.98, green: 0.74, blue: 0.02),
                        Color(red: 0.92, green: 0.26, blue: 0.21),
                        Color(red: 0.26, green: 0.52, blue: 0.96)
                    ]),
                    center: .center
                )
            )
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
