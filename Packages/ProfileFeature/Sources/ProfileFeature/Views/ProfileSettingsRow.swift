import SwiftUI
import DesignSystem

struct ProfileSettingsRow<Trailing: View>: View {
    let icon: String
    let title: String
    let action: (() -> Void)?
    let trailing: Trailing

    init(icon: String,
         title: String,
         action: (() -> Void)? = nil,
         @ViewBuilder trailing: () -> Trailing) {
        self.icon = icon
        self.title = title
        self.action = action
        self.trailing = trailing()
    }

    var body: some View {
        if let action {
            Button(action: action) {
                rowContent
            }
            .buttonStyle(.plain)
        } else {
            rowContent
        }
    }

    private var rowContent: some View {
        HStack(spacing: DeliceSpacing.md) {
            ZStack {
                RoundedRectangle(cornerRadius: DeliceRadius.md)
                    .fill(DeliceColors.brandAccent.opacity(0.18))
                    .frame(width: 32, height: 32)
                Image(systemName: icon)
                    .font(DeliceTypography.bodyMedium(size: 14))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(DeliceTypography.bodyMedium(size: 15))
                .foregroundStyle(DeliceColors.foreground)
            Spacer()
            trailing
        }
        .padding(.vertical, 10)
        .padding(.horizontal, DeliceSpacing.md)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

extension ProfileSettingsRow where Trailing == ChevronTrailing {
    init(icon: String, title: String, action: @escaping () -> Void) {
        self.init(icon: icon, title: title, action: action) {
            ChevronTrailing()
        }
    }
}

extension ProfileSettingsRow where Trailing == ValueTrailing {
    init(icon: String, title: String, value: String) {
        self.init(icon: icon, title: title, action: nil) {
            ValueTrailing(text: value)
        }
    }
}

struct ChevronTrailing: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(DeliceTypography.bodySemibold(size: 12))
            .foregroundStyle(DeliceColors.mutedFG)
            .accessibilityHidden(true)
    }
}

struct ValueTrailing: View {
    let text: String
    var body: some View {
        Text(text)
            .font(DeliceTypography.body(size: 14))
            .foregroundStyle(DeliceColors.mutedFG)
    }
}
