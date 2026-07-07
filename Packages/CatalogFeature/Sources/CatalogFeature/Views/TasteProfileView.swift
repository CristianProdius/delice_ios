import SwiftUI
import DesignSystem
import Networking

public struct TasteProfileView: View {
    @Bindable var viewModel: TasteProfileViewModel
    public var onRecommendationSelected: (TasteRecommendation) -> Void

    public init(viewModel: TasteProfileViewModel,
                onRecommendationSelected: @escaping (TasteRecommendation) -> Void = { _ in }) {
        self.viewModel = viewModel
        self.onRecommendationSelected = onRecommendationSelected
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                    header
                    optionGroup(title: "GOAL") {
                        chipRow(TasteProfileGoal.allCases, selection: viewModel.goal) { goal in
                            viewModel.goal = goal
                        } label: { label(for: $0) }
                    }
                    optionGroup(title: "LEVEL") {
                        chipRow(SkillLevel.allCases, selection: viewModel.skillLevel) { level in
                            viewModel.skillLevel = level
                        } label: { label(for: $0) }
                    }
                    optionGroup(title: "FLAVOR NOTES") {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: DeliceSpacing.sm)], spacing: DeliceSpacing.sm) {
                            ForEach(TasteFlavor.allCases, id: \.self) { flavor in
                                selectableChip(
                                    title: label(for: flavor),
                                    selected: viewModel.selectedFlavors.contains(flavor)
                                ) {
                                    viewModel.toggleFlavor(flavor)
                                }
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                        Text("ALLERGENS TO AVOID")
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .foregroundStyle(DeliceColors.brandAccent)
                            .tracking(2)
                        TextField("milk, nuts", text: $viewModel.allergensText)
                            #if os(iOS)
                            .textInputAutocapitalization(.never)
                            #endif
                            .font(DeliceTypography.body(size: 15))
                            .padding(DeliceSpacing.md)
                            .background(DeliceColors.cardSurface)
                            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
                    }

                    Button {
                        Task { await viewModel.loadRecommendations() }
                    } label: {
                        HStack(spacing: DeliceSpacing.sm) {
                            Text(viewModel.isLoading ? "Matching..." : "Get recommendations")
                            Image(systemName: "sparkles")
                                .accessibilityHidden(true)
                        }
                    }
                    .buttonStyle(DeliceButtonStyle.primary)
                    .disabled(viewModel.isLoading)

                    if let error = viewModel.errorMessage {
                        Text(error)
                            .font(DeliceTypography.body(size: 13))
                            .foregroundStyle(DeliceColors.destructive)
                    }

                    if !viewModel.recommendations.isEmpty {
                        recommendations
                    }
                }
                .padding(DeliceSpacing.lg)
            }
            .background(DeliceColors.background.ignoresSafeArea())
            .navigationTitle("Taste Profile")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            Text("TASTE PROFILE")
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.brandAccent)
                .tracking(2)
            Text("Match lessons and chocolate to your palate.")
                .font(DeliceTypography.displayBold(size: 24))
                .foregroundStyle(DeliceColors.brandPrimaryText)
            Text("Answer a few palate questions for live course and shop matches.")
                .font(DeliceTypography.body(size: 14))
                .foregroundStyle(DeliceColors.secondaryFG)
        }
    }

    private var recommendations: some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.md) {
            Text("MATCHES")
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.brandAccent)
                .tracking(2)

            ForEach(viewModel.recommendations) { item in
                Button {
                    onRecommendationSelected(item)
                } label: {
                    HStack(spacing: DeliceSpacing.md) {
                        AsyncImage(url: item.imageURL) { phase in
                            switch phase {
                            case .success(let image):
                                image.resizable().scaledToFill()
                            case .empty, .failure:
                                DeliceColors.brandAccent.opacity(0.16)
                            @unknown default:
                                DeliceColors.cardSurface
                            }
                        }
                        .frame(width: 58, height: 58)
                        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))
                        .accessibilityHidden(true)

                        VStack(alignment: .leading, spacing: DeliceSpacing.xs) {
                            Text(item.kind == .course ? "COURSE" : "SHOP")
                                .font(DeliceTypography.bodySemibold(size: 10))
                                .foregroundStyle(DeliceColors.brandAccent)
                                .tracking(1.5)
                            Text(item.title)
                                .font(DeliceTypography.bodySemibold(size: 15))
                                .foregroundStyle(DeliceColors.foreground)
                            Text(item.reason)
                                .font(DeliceTypography.body(size: 12))
                                .foregroundStyle(DeliceColors.secondaryFG)
                                .lineLimit(2)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(DeliceTypography.bodySemibold(size: 12))
                            .foregroundStyle(DeliceColors.mutedFG)
                            .accessibilityHidden(true)
                    }
                    .padding(DeliceSpacing.md)
                    .background(DeliceColors.cardSurface)
                    .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
                }
                .buttonStyle(.plain)
                .accessibilityElement(children: .combine)
            }
        }
    }

    @ViewBuilder
    private func optionGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
            Text(title)
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.brandAccent)
                .tracking(2)
            content()
        }
    }

    private func chipRow<Value: Hashable>(_ values: [Value],
                                          selection: Value,
                                          onSelect: @escaping (Value) -> Void,
                                          label: @escaping (Value) -> String) -> some View {
        HStack(spacing: DeliceSpacing.sm) {
            ForEach(values, id: \.self) { value in
                selectableChip(title: label(value), selected: value == selection) {
                    onSelect(value)
                }
            }
        }
    }

    private func selectableChip(title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(DeliceTypography.bodySemibold(size: 12))
                .foregroundStyle(selected ? .white : DeliceColors.brandPrimaryText)
                .padding(.horizontal, DeliceSpacing.md)
                .padding(.vertical, DeliceSpacing.sm)
                .frame(minHeight: 44)
                .background(
                    Capsule().fill(selected ? DeliceColors.brandPrimary : DeliceColors.cardSurface)
                )
                .overlay(
                    Capsule().strokeBorder(DeliceColors.brandAccent.opacity(selected ? 0 : 0.35), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func label(for goal: TasteProfileGoal) -> String {
        switch goal {
        case .learn: return "Learn"
        case .shop: return "Shop"
        case .gift: return "Gift"
        case .practice: return "Practice"
        }
    }

    private func label(for level: SkillLevel) -> String {
        switch level {
        case .beginner: return "Beginner"
        case .intermediate: return "Intermediate"
        case .advanced: return "Advanced"
        }
    }

    private func label(for flavor: TasteFlavor) -> String {
        switch flavor {
        case .dark: return "Dark"
        case .milk: return "Milk"
        case .fruit: return "Fruit"
        case .nuts: return "Nuts"
        case .caramel: return "Caramel"
        case .classic: return "Classic"
        }
    }
}

public struct TasteProfileEntryCard: View {
    public var action: () -> Void

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DeliceSpacing.md) {
                Image(systemName: "slider.horizontal.3")
                    .font(DeliceTypography.bodySemibold(size: 18))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(DeliceColors.brandAccent.opacity(0.18)))
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: DeliceSpacing.xs) {
                    Text("Taste Profile")
                        .font(DeliceTypography.displayBold(size: 18))
                        .foregroundStyle(DeliceColors.brandPrimaryText)
                    Text("Answer a few palate questions for live course and shop matches.")
                        .font(DeliceTypography.body(size: 13))
                        .foregroundStyle(DeliceColors.secondaryFG)
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(DeliceTypography.bodySemibold(size: 12))
                    .foregroundStyle(DeliceColors.mutedFG)
                    .accessibilityHidden(true)
            }
            .padding(DeliceSpacing.md)
            .background(DeliceColors.cardSurface)
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
            .overlay(
                RoundedRectangle(cornerRadius: DeliceRadius.xl)
                    .strokeBorder(DeliceColors.brandAccent.opacity(0.18), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}
