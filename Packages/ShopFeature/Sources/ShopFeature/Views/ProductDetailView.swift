import SwiftUI
import DesignSystem
import Networking

public struct ProductDetailView: View {
    @Bindable var viewModel: ProductDetailViewModel
    @State private var showSafari: Bool = false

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
                        showSafari = true
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: "safari")
                                .accessibilityHidden(true)
                            Text(String(localized: "shop.orderCTA",
                                        defaultValue: "Order on delice.academy"))
                        }
                    }
                    .buttonStyle(DeliceButtonStyle.primary)
                    .disabled(product.availability == .outOfStock)
                    .sheet(isPresented: $showSafari) {
                        if let url = productPageURL {
                            SafariView(url: url)
                        }
                    }

                    Text(String(localized: "shop.orderCTAHint",
                                defaultValue: "Opens delice.academy in an in-app browser."))
                        .font(DeliceTypography.body(size: 11))
                        .foregroundStyle(DeliceColors.mutedFG)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 4)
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

    private var productPageURL: URL? {
        guard let product = viewModel.product else { return nil }
        return URL(string: "https://delice.academy/shop/\(product.slug)")
    }
}
