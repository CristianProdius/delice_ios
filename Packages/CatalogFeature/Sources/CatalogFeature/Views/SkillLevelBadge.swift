import SwiftUI
import DesignSystem
import Networking

struct SkillLevelBadge: View {
    let level: SkillLevel
    var body: some View {
        Text(label)
            .font(DeliceTypography.bodySemibold(size: 11))
            .padding(.horizontal, 8).padding(.vertical, 4)
            .background(color)
            .foregroundStyle(.white)
            .clipShape(Capsule())
    }
    private var label: String {
        switch level {
        case .beginner: "Beginner"
        case .intermediate: "Intermediate"
        case .advanced: "Advanced"
        }
    }
    private var color: Color {
        switch level {
        case .beginner: DeliceColors.skillLevelBeginner
        case .intermediate: DeliceColors.skillLevelIntermediate
        case .advanced: DeliceColors.skillLevelAdvanced
        }
    }
}
