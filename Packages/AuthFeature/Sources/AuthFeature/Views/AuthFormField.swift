import SwiftUI
import DesignSystem

struct AuthFormField: View {
    enum Kind {
        case email, password, newPassword, firstName, lastName, text
    }

    struct TrailingLink {
        let text: String
        let action: () -> Void
    }

    let title: String
    let placeholder: String
    @Binding var text: String
    let kind: Kind
    let trailingLink: TrailingLink?
    let errorMessage: String?

    @FocusState private var isFocused: Bool

    init(_ title: String,
         placeholder: String,
         text: Binding<String>,
         kind: Kind = .text,
         trailingLink: TrailingLink? = nil,
         errorMessage: String? = nil) {
        self.title = title
        self.placeholder = placeholder
        self._text = text
        self.kind = kind
        self.trailingLink = trailingLink
        self.errorMessage = errorMessage
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                Text(title)
                    .font(DeliceTypography.bodyMedium(size: 13))
                    .foregroundStyle(DeliceColors.secondaryFG)
                Spacer(minLength: 0)
                if let link = trailingLink {
                    Button(action: link.action) {
                        Text(link.text)
                            .font(DeliceTypography.bodyMedium(size: 12))
                            .foregroundStyle(DeliceColors.brandPrimaryText)
                    }
                }
            }

            field
                .font(DeliceTypography.body(size: 15))
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(
                    RoundedRectangle(cornerRadius: DeliceRadius.lg)
                        .fill(DeliceColors.background)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: DeliceRadius.lg)
                        .strokeBorder(
                            isFocused ? DeliceColors.brandPrimary.opacity(0.55)
                                      : DeliceColors.foreground.opacity(0.12),
                            lineWidth: isFocused ? 1.5 : 1
                        )
                )
                .focused($isFocused)
                .animation(DeliceMotion.fast, value: isFocused)

            if let errorMessage {
                HStack(alignment: .center, spacing: 4) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(DeliceTypography.bodySemibold(size: 11))
                        .accessibilityHidden(true)
                    Text(errorMessage)
                        .font(DeliceTypography.body(size: 12))
                }
                .foregroundStyle(DeliceColors.destructive)
                .padding(.top, 2)
                .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private var field: some View {
        switch kind {
        case .password, .newPassword:
            secure
        default:
            text_
        }
    }

    @ViewBuilder
    private var text_: some View {
        let f = TextField(placeholder, text: $text)
        #if os(iOS)
        f
            .textInputAutocapitalization(autocap)
            .keyboardType(keyboardType)
            .textContentType(contentType)
            .autocorrectionDisabled(kind == .email)
        #else
        f
        #endif
    }

    @ViewBuilder
    private var secure: some View {
        let f = SecureField(placeholder, text: $text)
        #if os(iOS)
        f.textContentType(contentType)
        #else
        f
        #endif
    }

    #if os(iOS)
    private var autocap: TextInputAutocapitalization {
        switch kind {
        case .email: return .never
        case .firstName, .lastName: return .words
        default: return .sentences
        }
    }

    private var keyboardType: UIKeyboardType {
        kind == .email ? .emailAddress : .default
    }

    private var contentType: UITextContentType? {
        switch kind {
        case .email: return .emailAddress
        case .password: return .password
        case .newPassword: return .newPassword
        case .firstName: return .givenName
        case .lastName: return .familyName
        case .text: return nil
        }
    }
    #endif
}
