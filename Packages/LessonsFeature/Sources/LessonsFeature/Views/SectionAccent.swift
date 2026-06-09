import SwiftUI
import DesignSystem

struct SectionAccent: View {
    var body: some View {
        Rectangle()
            .fill(DeliceColors.brandAccent)
            .frame(width: 32, height: 2)
            .padding(.vertical, DeliceSpacing.sm)
    }
}
