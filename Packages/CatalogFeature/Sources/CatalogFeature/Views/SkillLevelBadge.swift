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
        case .beginner: Color.green.opacity(0.85)
        case .intermediate: Color.orange.opacity(0.85)
        case .advanced: Color.red.opacity(0.85)
        }
    }
}
