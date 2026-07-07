import SwiftUI
import DesignSystem
import AppCore

/// First auth surface: a full-bleed Délice hero photo with the brand logo centered in the
/// image, an EN/RU language toggle, and a compact white card (anchored to the bottom) carrying
/// the welcome message and the two entry actions (Login / Create account).
public struct WelcomeView: View {
    @Environment(LocaleStore.self) private var locale

    var onLogin: () -> Void
    var onSignUp: () -> Void

    public init(onLogin: @escaping () -> Void, onSignUp: @escaping () -> Void) {
        self.onLogin = onLogin
        self.onSignUp = onSignUp
    }

    public var body: some View {
        ZStack(alignment: .topTrailing) {
            GeometryReader { geo in
                VStack(spacing: 0) {
                    ZStack {
                        heroBackground
                        wordmark
                    }
                    .frame(width: geo.size.width)
                    .frame(maxHeight: .infinity)
                    .clipped()

                    card
                        .padding(.top, -28)   // slide the curved card up over the photo
                }
                .frame(width: geo.size.width, height: geo.size.height, alignment: .top)
                .background(DeliceColors.background)
            }
            .ignoresSafeArea()

            languageToggle
                .padding(.trailing, DeliceSpacing.lg)
                .padding(.top, DeliceSpacing.sm)
        }
    }

    // MARK: - Language toggle

    private var languageToggle: some View {
        HStack(spacing: DeliceSpacing.xs) {
            langSegment("EN", .en)
            langSegment("RU", .ru)
        }
        .padding(DeliceSpacing.xs)
        .background(Capsule().fill(.black.opacity(0.30)))
        .overlay(Capsule().strokeBorder(.white.opacity(0.30), lineWidth: 1))
    }

    private func langSegment(_ title: String, _ loc: AppLocale) -> some View {
        let selected = locale.current == loc
        return Button {
            if locale.current != loc { locale.current = loc }
        } label: {
            Text(title)
                .font(DeliceTypography.bodySemibold(size: 13))
                .foregroundStyle(selected ? DeliceColors.brandPrimaryText : .white)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Capsule())
                .background(Capsule().fill(selected ? DeliceColors.background : Color.clear))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(loc.displayName))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    // MARK: - Hero

    private var heroBackground: some View {
        Group {
            if let hero = DeliceAssets.authHero {
                hero.resizable().scaledToFill()
            } else {
                DeliceColors.brandPrimary
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .overlay(
            LinearGradient(
                colors: [.black.opacity(0.12), .clear, .black.opacity(0.22)],
                startPoint: .top, endPoint: .bottom
            )
        )
    }

    @ViewBuilder
    private var wordmark: some View {
        Group {
            if let logo = DeliceAssets.logoFull {
                logo
                    .resizable()
                    .scaledToFit()
                    .frame(width: 220)
            } else {
                VStack(spacing: DeliceSpacing.xs) {
                    Text("DÉLICE")
                        .font(DeliceTypography.display(size: 34))
                        .tracking(5)
                        .foregroundStyle(.white)
                    Text(appString(localized: "auth.footerTagline", defaultValue: "Chocolate & Berries"))
                        .font(DeliceTypography.body(size: 14))
                        .italic()
                        .foregroundStyle(.white.opacity(0.92))
                }
            }
        }
        .shadow(color: .black.opacity(0.45), radius: 12, y: 2)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Délice — Chocolate & Berries"))
    }

    // MARK: - Card

    private var card: some View {
        VStack(spacing: DeliceSpacing.lg) {
            VStack(spacing: DeliceSpacing.sm) {
                Text(appString(localized: "auth.welcome", defaultValue: "Welcome"))
                    .font(DeliceTypography.displayBold(size: 32))
                    .foregroundStyle(DeliceColors.brandPrimaryText)

                Text(appString(localized: "auth.welcomeTagline",
                            defaultValue: "Learn the art of chocolate and pastry — from your first ganache to showpiece desserts."))
                    .font(DeliceTypography.body(size: 15))
                    .foregroundStyle(DeliceColors.secondaryFG)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)   // keep longer translations (e.g. RU) to 2 lines
                    .frame(maxWidth: .infinity)
            }

            VStack(spacing: DeliceSpacing.md) {
                Button(action: onLogin) {
                    Text(appString(localized: "auth.login", defaultValue: "Login"))
                }
                .buttonStyle(PillButtonStyle(kind: .solid))

                Button(action: onSignUp) {
                    Text(appString(localized: "auth.createAccount", defaultValue: "Create account"))
                }
                .buttonStyle(PillButtonStyle(kind: .outline))
            }
        }
        .padding(.horizontal, DeliceSpacing.xl)
        .padding(.top, DeliceSpacing.xl)
        .padding(.bottom, DeliceSpacing.xxl + DeliceSpacing.sm)   // clear the home indicator
        .frame(maxWidth: .infinity)
        .background(
            DeliceColors.background
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28))
        )
    }
}

/// Full-width pill (capsule) button used on the welcome screen, matching the reference layout.
struct PillButtonStyle: ButtonStyle {
    enum Kind { case solid, outline }
    var kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(DeliceTypography.bodySemibold(size: 16))
            .foregroundStyle(kind == .solid ? Color.white : DeliceColors.brandPrimaryText)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(
                Capsule().fill(kind == .solid
                    ? DeliceColors.brandPrimary
                    : DeliceColors.brandAccent.opacity(0.18))
            )
            .overlay {
                if kind == .outline {
                    Capsule().strokeBorder(DeliceColors.brandAccent.opacity(0.55), lineWidth: 1)
                }
            }
            .opacity(configuration.isPressed ? 0.92 : 1)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(DeliceMotion.fast, value: configuration.isPressed)
    }
}
