import SwiftUI
import DesignSystem
import Networking

public struct ProductDetailView: View {
    @Bindable var viewModel: ProductDetailViewModel

    public init(viewModel: ProductDetailViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ScrollView {
            if let product = viewModel.product {
                VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                    AsyncImage(url: product.imageURL) { phase in
                        if let img = phase.image { img.resizable().scaledToFill() }
                        else { Rectangle().fill(DeliceColors.cardSurface) }
                    }
                    .aspectRatio(1, contentMode: .fill)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))

                    VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                        Text(product.category.uppercased())
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .tracking(2)
                            .foregroundStyle(DeliceColors.brandAccent)

                        Text(product.name)
                            .font(DeliceTypography.displayBold(size: 28))
                            .foregroundStyle(DeliceColors.brandPrimaryText)

                        if let s = product.shortDescription {
                            Text(s)
                                .font(DeliceTypography.body(size: 16))
                                .italic()
                                .foregroundStyle(DeliceColors.secondaryFG)
                        }

                        HStack(spacing: DeliceSpacing.md) {
                            Text(product.price.formatted(.currency(code: product.currency).precision(.fractionLength(0...2))))
                                .font(DeliceTypography.displayBold(size: 26))
                                .foregroundStyle(DeliceColors.brandPrimaryText)
                                .monospacedDigit()
                            if let g = product.weightGrams {
                                Text("· \(g)g")
                                    .font(DeliceTypography.body(size: 14))
                                    .foregroundStyle(DeliceColors.mutedFG)
                            }
                            Spacer()
                        }
                        .padding(.top, DeliceSpacing.xs)
                    }

                    if let desc = product.description {
                        Text(desc)
                            .font(DeliceTypography.body(size: 15))
                            .foregroundStyle(DeliceColors.foreground)
                    }

                    if !product.allergens.isEmpty {
                        VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                            Text(String(localized: "shop.allergens",
                                        defaultValue: "Allergens"))
                                .font(DeliceTypography.bodySemibold(size: 13))
                                .tracking(0.5)
                                .foregroundStyle(DeliceColors.brandPrimaryText)
                            HStack(spacing: 6) {
                                ForEach(product.allergens, id: \.self) { allergen in
                                    Text(allergen.capitalized)
                                        .font(DeliceTypography.body(size: 12))
                                        .padding(.horizontal, 10).padding(.vertical, 5)
                                        .background(Capsule().fill(DeliceColors.brandAccent.opacity(0.18)))
                                }
                            }
                        }
                        .padding(DeliceSpacing.md)
                        .background(DeliceColors.cardSurface)
                        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
                    }

                    Button {
                        // Phase 3 — physical checkout via SFSafariViewController to web PayPal.
                        // For now a no-op CTA.
                    } label: {
                        Text(String(localized: "shop.checkout",
                                    defaultValue: "Continue on web"))
                    }
                    .buttonStyle(DeliceButtonStyle.primary)
                    .disabled(product.availability == .outOfStock)
                }
                .padding(DeliceSpacing.lg)
            } else if viewModel.isLoading {
                ProgressView().padding(.top, DeliceSpacing.xxl)
            } else if let err = viewModel.errorMessage {
                Text(err).foregroundStyle(DeliceColors.destructive).padding(DeliceSpacing.lg)
            }
        }
        .background(DeliceColors.background)
        .task { await viewModel.load() }
    }
}
