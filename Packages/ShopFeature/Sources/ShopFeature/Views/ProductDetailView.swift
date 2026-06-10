import SwiftUI
import DesignSystem
import Networking
import AppCore

public struct ProductDetailView: View {
    @Bindable var viewModel: ProductDetailViewModel
    @Environment(CartStore.self) private var cart
    @State private var showAdded: Bool = false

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
                        addCurrentToCart(product)
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "bag.badge.plus")
                                .accessibilityHidden(true)
                            Text(String(localized: "shop.addToCart",
                                        defaultValue: "Add to cart"))
                        }
                    }
                    .buttonStyle(DeliceButtonStyle.primary)
                    .disabled(product.availability == .outOfStock)

                    if showAdded {
                        Text(String(localized: "shop.addedToast",
                                    defaultValue: "Added to cart"))
                            .font(DeliceTypography.bodySemibold(size: 12))
                            .foregroundStyle(DeliceColors.brandPrimaryText)
                            .padding(.horizontal, 12).padding(.vertical, 6)
                            .background(Capsule().fill(DeliceColors.brandAccent.opacity(0.25)))
                            .transition(.opacity)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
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

    /// Adapts the full `ProductDetail` into a `ProductSummary` so the same
    /// add-to-cart API used by ProductCardView calls (when wired) works here.
    private func addCurrentToCart(_ product: ProductDetail) {
        let summary = ProductSummary(
            id: product.id,
            name: product.name,
            slug: product.slug,
            shortDescription: product.shortDescription,
            price: product.price,
            currency: product.currency,
            category: product.category,
            featured: product.featured,
            availability: product.availability,
            imageURL: product.imageURL,
            weightGrams: product.weightGrams
        )
        cart.add(summary)
        withAnimation { showAdded = true }
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            withAnimation { showAdded = false }
        }
    }
}
