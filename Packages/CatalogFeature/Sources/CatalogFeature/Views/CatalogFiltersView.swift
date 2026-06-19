import SwiftUI
import DesignSystem
import Networking

struct CatalogFiltersView: View {
    @Bindable var viewModel: CatalogViewModel

    var body: some View {
        VStack(spacing: DeliceSpacing.md) {
            searchField
            categoryChips
            skillChips

            if viewModel.hasActiveFilters {
                Button {
                    withAnimation(.easeOut(duration: 0.18)) { viewModel.clearFilters() }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 11))
                            .accessibilityHidden(true)
                        Text(String(localized: "catalog.clearFilters",
                                    defaultValue: "Clear filters"))
                            .font(DeliceTypography.bodySemibold(size: 12))
                    }
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
            TextField(
                String(localized: "catalog.searchPlaceholder",
                       defaultValue: "Search courses"),
                text: $viewModel.searchText
            )
            .font(DeliceTypography.body(size: 14))
            .submitLabel(.search)
            if !viewModel.searchText.isEmpty {
                Button {
                    viewModel.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundStyle(DeliceColors.mutedFG)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(String(localized: "common.clear", defaultValue: "Clear")))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(DeliceColors.cardSurface)
        .clipShape(Capsule())
        .overlay(
            Capsule().strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
    }

    private var categoryChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(CourseType.allCases, id: \.self) { type in
                    chip(
                        label: categoryLabel(type),
                        isSelected: viewModel.selectedCategories.contains(type),
                        action: { withAnimation(.easeOut(duration: 0.15)) {
                            viewModel.toggleCategory(type)
                        }}
                    )
                }
            }
        }
        .scrollClipDisabled()
    }

    private var skillChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(SkillLevel.allCases, id: \.self) { level in
                    chip(
                        label: skillLabel(level),
                        isSelected: viewModel.selectedSkillLevels.contains(level),
                        action: { withAnimation(.easeOut(duration: 0.15)) {
                            viewModel.toggleSkillLevel(level)
                        }}
                    )
                }
            }
        }
        .scrollClipDisabled()
    }

    @ViewBuilder
    private func chip(label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(DeliceTypography.bodySemibold(size: 12))
                .foregroundStyle(isSelected ? .white : DeliceColors.brandPrimaryText)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    Capsule().fill(isSelected ? DeliceColors.brandPrimary : DeliceColors.cardSurface)
                )
                .overlay(
                    Capsule().strokeBorder(
                        isSelected ? Color.clear : DeliceColors.foreground.opacity(0.10),
                        lineWidth: 1
                    )
                )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }

    private func categoryLabel(_ type: CourseType) -> String {
        switch type {
        case .course:      String(localized: "catalog.cat.course", defaultValue: "Courses")
        case .masterclass: String(localized: "catalog.cat.masterclass", defaultValue: "Masterclasses")
        case .event:       String(localized: "catalog.cat.event", defaultValue: "Events")
        case .workshop:    String(localized: "catalog.cat.workshop", defaultValue: "Workshops")
        }
    }

    private func skillLabel(_ level: SkillLevel) -> String {
        switch level {
        case .beginner:     String(localized: "catalog.skill.beginner", defaultValue: "Beginner")
        case .intermediate: String(localized: "catalog.skill.intermediate", defaultValue: "Intermediate")
        case .advanced:     String(localized: "catalog.skill.advanced", defaultValue: "Advanced")
        }
    }
}
