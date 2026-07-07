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
                    withAnimation(DeliceMotion.standard) { viewModel.clearFilters() }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "xmark.circle.fill")
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .accessibilityHidden(true)
                        Text(appString(localized: "catalog.clearFilters",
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
                .font(DeliceTypography.bodyMedium(size: 13))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
            TextField(
                appString(localized: "catalog.searchPlaceholder",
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
                        .font(DeliceTypography.bodySemibold(size: 13))
                        .foregroundStyle(DeliceColors.mutedFG)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(appString(localized: "common.clear", defaultValue: "Clear")))
            }
        }
        .padding(.horizontal, DeliceSpacing.md)
        .padding(.vertical, DeliceSpacing.sm)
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
                        action: { withAnimation(DeliceMotion.fast) {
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
                        action: { withAnimation(DeliceMotion.fast) {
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
                .padding(.horizontal, DeliceSpacing.md)
                .padding(.vertical, DeliceSpacing.sm)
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
        case .course:      appString(localized: "catalog.cat.course", defaultValue: "Courses")
        case .masterclass: appString(localized: "catalog.cat.masterclass", defaultValue: "Masterclasses")
        case .event:       appString(localized: "catalog.cat.event", defaultValue: "Events")
        case .workshop:    appString(localized: "catalog.cat.workshop", defaultValue: "Workshops")
        }
    }

    private func skillLabel(_ level: SkillLevel) -> String {
        switch level {
        case .beginner:     appString(localized: "catalog.skill.beginner", defaultValue: "Beginner")
        case .intermediate: appString(localized: "catalog.skill.intermediate", defaultValue: "Intermediate")
        case .advanced:     appString(localized: "catalog.skill.advanced", defaultValue: "Advanced")
        }
    }
}
