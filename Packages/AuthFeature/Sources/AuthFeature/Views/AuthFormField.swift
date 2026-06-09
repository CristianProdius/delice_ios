import SwiftUI
import DesignSystem

struct AuthFormField: View {
    enum Kind {
        case email, password, newPassword, firstName, lastName, text
    }

    let title: String
    let placeholder: String
    @Binding var text: String
    let kind: Kind

    @FocusState private var isFocused: Bool

    init(_ title: String,
         placeholder: String,
         text: Binding<String>,
         kind: Kind = .text) {
        self.title = title
        self.placeholder = placeholder
        self._text = text
        self.kind = kind
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(DeliceTypography.bodyMedium(size: 13))
                .foregroundStyle(DeliceColors.secondaryFG)

            field
                .font(DeliceTypography.body(size: 15))
                .padding(.horizontal, 14)
                .padding(.vertical, 13)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(DeliceColors.background)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(
                            isFocused ? DeliceColors.brandPrimary.opacity(0.55)
                                      : DeliceColors.foreground.opacity(0.12),
                            lineWidth: isFocused ? 1.5 : 1
                        )
                )
                .focused($isFocused)
                .animation(.easeOut(duration: 0.15), value: isFocused)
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

#Preview {
    VStack(spacing: 16) {
        AuthFormField("Email", placeholder: "you@example.com", text: .constant(""), kind: .email)
        AuthFormField("Password", placeholder: "••••••••", text: .constant(""), kind: .password)
    }
    .padding()
}
