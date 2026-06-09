import SwiftUI
import DesignSystem

struct GoogleSignInButton: View {
    var onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                GoogleGMark()
                    .frame(width: 18, height: 18)

                Text(String(localized: "auth.continueGoogle",
                            defaultValue: "Continue with Google"))
                    .font(DeliceTypography.bodySemibold(size: 15))
                    .foregroundStyle(Color(white: 0.15))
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
}

private struct GoogleGMark: View {
    var body: some View {
        // Approximation of Google's G mark using the four brand colors swept around the G shape.
        // Faithful enough at small sizes; designed for the OAuth button row.
        ZStack {
            Text("G")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundStyle(
                    AngularGradient(
                        gradient: Gradient(colors: [
                            Color(red: 0.26, green: 0.52, blue: 0.96), // blue
                            Color(red: 0.20, green: 0.66, blue: 0.33), // green
                            Color(red: 0.98, green: 0.74, blue: 0.02), // yellow
                            Color(red: 0.92, green: 0.26, blue: 0.21), // red
                            Color(red: 0.26, green: 0.52, blue: 0.96)  // blue (loop)
                        ]),
                        center: .center
                    )
                )
        }
    }
}

#Preview {
    GoogleSignInButton(onTap: {})
        .padding()
}
