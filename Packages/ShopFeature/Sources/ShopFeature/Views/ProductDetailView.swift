import SwiftUI
import DesignSystem
import Networking
import AppCore

public struct ProductDetailView: View {
    @Bindable var viewModel: ProductDetailViewModel
    public var onAskAI: ((AIContext) -> Void)?
    @Environment(CartStore.self) private var cart
    @State private var showAdded: Bool = false
    @State private var selectedImageIndex: Int = 0

    public init(viewModel: ProductDetailViewModel,
                onAskAI: ((AIContext) -> Void)? = nil) {
        self.viewModel = viewModel
        self.onAskAI = onAskAI
    }

    public var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            VStack(spacing: 0) {
                ScrollView {
                    if let product = viewModel.product {
                        VStack(spacing: 0) {
                            hero(product: product, width: width)
                            details(product: product)
                        }
                        .frame(width: width)
                    } else if viewModel.isLoading {
                        loadingState
                            .frame(width: width)
                            .padding(.top, DeliceSpacing.xxl)
                    } else if let err = viewModel.errorMessage {
                        errorState(err)
                            .padding(DeliceSpacing.lg)
                            .frame(width: width)
                    }
                }

                if let product = viewModel.product {
                    stickyCTA(product: product)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .background(DeliceColors.background.ignoresSafeArea())
            #if os(iOS)
            .toolbarBackground(.hidden, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            #endif
            .task { await viewModel.load() }
        }
    }

    // MARK: - Hero

    @ViewBuilder
    private func hero(product: ProductDetail, width: CGFloat) -> some View {
        let images: [URL?] = {
            var arr: [URL?] = [product.imageURL]
            arr.append(contentsOf: product.galleryImageURLs.map { Optional($0) })
            return arr.isEmpty ? [nil] : arr
        }()

        ZStack(alignment: .bottomLeading) {
            TabView(selection: $selectedImageIndex) {
                ForEach(Array(images.enumerated()), id: \.offset) { idx, url in
                    AsyncImage(url: url) { phase in
                        Group {
                            switch phase {
                            case .success(let img):
                                img.resizable().scaledToFill()
                            case .empty, .failure:
                                LinearGradient(
                                    colors: [DeliceColors.cardSurface, DeliceColors.brandAccent.opacity(0.18)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                )
                            @unknown default:
                                DeliceColors.cardSurface
                            }
                        }
                    }
                    .frame(width: width, height: width)
                    .clipped()
                    .tag(idx)
                }
            }
            #if os(iOS)
            .tabViewStyle(.page(indexDisplayMode: images.count > 1 ? .always : .never))
            #endif
            .frame(width: width, height: width)

            LinearGradient(
                colors: [.black.opacity(0.55), .black.opacity(0)],
                startPoint: .bottom, endPoint: .top
            )
            .frame(height: 140)
            .allowsHitTesting(false)

            VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                HStack(spacing: DeliceSpacing.sm) {
                    if let category = product.category, !category.isEmpty {
                        Text(category.uppercased())
                            .font(DeliceTypography.bodySemibold(size: 11))
                            .tracking(2)
                            .foregroundStyle(.white)
                            .padding(.horizontal, DeliceSpacing.md)
                            .padding(.vertical, DeliceSpacing.xs + 1)
                            .background(Capsule().fill(DeliceColors.brandAccent.opacity(0.92)))
                    }

                    availabilityBadge(product.availability)
                }
                Text(product.name)
                    .font(DeliceTypography.displayBold(size: 28))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.35), radius: 6, y: 1)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, DeliceSpacing.lg)
            .padding(.bottom, DeliceSpacing.lg)
        }
        .frame(width: width, height: width)
    }

    @ViewBuilder
    private func availabilityBadge(_ availability: ProductAvailability) -> some View {
        let (text, color): (String, Color) = {
            switch availability {
            case .inStock:    return ("In stock", DeliceColors.skillLevelBeginner)
            case .lowStock:   return ("Low stock", DeliceColors.skillLevelIntermediate)
            case .preorder:   return ("Pre-order", DeliceColors.brandAccent)
            case .outOfStock: return ("Sold out", DeliceColors.destructive)
            }
        }()
        HStack(spacing: DeliceSpacing.xs) {
            Circle().fill(color).frame(width: DeliceSpacing.sm, height: DeliceSpacing.sm)
            Text(text.uppercased())
                .font(DeliceTypography.bodySemibold(size: 10))
                .tracking(1.5)
                .foregroundStyle(.white)
        }
        .padding(.horizontal, DeliceSpacing.sm + 1)
        .padding(.vertical, DeliceSpacing.xs + 1)
        .background(Capsule().fill(.black.opacity(0.42)))
        .overlay(Capsule().strokeBorder(.white.opacity(0.25), lineWidth: 0.5))
    }

    // MARK: - Details

    @ViewBuilder
    private func details(product: ProductDetail) -> some View {
        VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
            // Price row
            HStack(alignment: .firstTextBaseline, spacing: DeliceSpacing.sm) {
                Text(product.price.formatted(.currency(code: product.currency).precision(.fractionLength(0...2))))
                    .font(DeliceTypography.displayBold(size: 30))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .monospacedDigit()
                if let g = product.weightGrams {
                    Text("· \(g)g")
                        .font(DeliceTypography.body(size: 14))
                        .foregroundStyle(DeliceColors.mutedFG)
                }
                Spacer()
            }

            if let s = product.shortDescription, !s.isEmpty {
                Text(s)
                    .font(DeliceTypography.body(size: 16))
                    .italic()
                    .foregroundStyle(DeliceColors.secondaryFG)
            }

            if let onAskAI {
                Button {
                    onAskAI(.product(productSlug: product.slug))
                } label: {
                    HStack(spacing: DeliceSpacing.sm) {
                        Image(systemName: "sparkles")
                            .font(DeliceTypography.bodySemibold(size: 14))
                            .accessibilityHidden(true)
                        Text(appString(localized: "ai.askProduct", defaultValue: "Ask AI for pairings"))
                            .font(DeliceTypography.bodySemibold(size: 14))
                        Spacer()
                        Image(systemName: "arrow.right")
                            .font(DeliceTypography.bodySemibold(size: 12))
                            .accessibilityHidden(true)
                    }
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .padding(DeliceSpacing.md)
                    .frame(minHeight: 44)
                    .background(DeliceColors.brandAccent.opacity(0.16))
                    .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
                }
                .buttonStyle(.plain)
            }

            if let desc = product.description, !desc.isEmpty {
                VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                    sectionEyebrow(appString(localized: "shop.aboutEyebrow",
                                          defaultValue: "ABOUT"))
                    Text(desc)
                        .font(DeliceTypography.body(size: 15))
                        .foregroundStyle(DeliceColors.foreground)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if !product.allergens.isEmpty {
                VStack(alignment: .leading, spacing: DeliceSpacing.sm) {
                    sectionEyebrow(appString(localized: "shop.allergens",
                                          defaultValue: "ALLERGENS"))
                    FlowChips(values: product.allergens.map { $0.capitalized })
                }
                .padding(DeliceSpacing.md)
                .background(DeliceColors.cardSurface)
                .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
            }
        }
        .padding(DeliceSpacing.lg)
        .padding(.bottom, DeliceSpacing.md)
    }

    @ViewBuilder
    private func sectionEyebrow(_ text: String) -> some View {
        HStack(spacing: DeliceSpacing.sm) {
            Rectangle()
                .fill(DeliceColors.brandAccent)
                .frame(width: 18, height: 1.5)
            Text(text)
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.brandAccent)
                .tracking(2.5)
        }
    }

    // MARK: - Sticky CTA

    @ViewBuilder
    private func stickyCTA(product: ProductDetail) -> some View {
        let isAvailable = product.availability != .outOfStock
        VStack(spacing: 0) {
            Divider().opacity(0.4)
            VStack(spacing: DeliceSpacing.xs) {
                HStack(spacing: DeliceSpacing.md) {
                    VStack(alignment: .leading, spacing: DeliceSpacing.xs / 2) {
                        Text(appString(localized: "shop.priceLabel", defaultValue: "Price"))
                            .font(DeliceTypography.body(size: 10))
                            .tracking(1.5)
                            .foregroundStyle(DeliceColors.mutedFG)
                        Text(product.price.formatted(.currency(code: product.currency).precision(.fractionLength(0...2))))
                            .font(DeliceTypography.displayBold(size: 20))
                            .foregroundStyle(DeliceColors.brandPrimaryText)
                            .monospacedDigit()
                    }

                    Spacer(minLength: DeliceSpacing.md)

                    Button {
                        addCurrentToCart(product)
                    } label: {
                        HStack(spacing: DeliceSpacing.sm) {
                            Image(systemName: isAvailable ? (showAdded ? "checkmark" : "bag.badge.plus") : "xmark.circle")
                                .font(DeliceTypography.bodySemibold(size: 13))
                                .accessibilityHidden(true)
                            Text(isAvailable
                                 ? (showAdded
                                    ? appString(localized: "shop.addedToast", defaultValue: "Added")
                                    : appString(localized: "shop.addToCart", defaultValue: "Add to cart"))
                                 : appString(localized: "shop.soldOut", defaultValue: "Sold out"))
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(DeliceButtonStyle(variant: isAvailable ? .primary : .secondary))
                    .frame(minWidth: 160)
                    .disabled(!isAvailable)
                }

                Text(isAvailable
                     ? appString(localized: "shop.checkoutHandoff",
                               defaultValue: "Adds to your cart for secure checkout on delice.academy.")
                     : appString(localized: "shop.outOfStockHint",
                               defaultValue: "This batch is unavailable right now."))
                    .font(DeliceTypography.body(size: 11))
                    .foregroundStyle(DeliceColors.mutedFG)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, DeliceSpacing.lg)
            .padding(.vertical, DeliceSpacing.md)
            .background(DeliceColors.cardSurface)
        }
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
        withAnimation(.easeOut(duration: 0.2)) { showAdded = true }
        Task {
            try? await Task.sleep(nanoseconds: 1_500_000_000)
            withAnimation(.easeOut(duration: 0.2)) { showAdded = false }
        }
    }

    // MARK: - Loading skeleton

    @ViewBuilder
    private var loadingState: some View {
        VStack(spacing: DeliceSpacing.lg) {
            Rectangle()
                .fill(DeliceColors.cardSurface)
                .aspectRatio(1, contentMode: .fit)
            VStack(alignment: .leading, spacing: DeliceSpacing.md) {
                RoundedRectangle(cornerRadius: DeliceRadius.sm)
                    .fill(DeliceColors.foreground.opacity(0.12))
                    .frame(height: DeliceSpacing.xxl - DeliceSpacing.xs)
                    .padding(.trailing, DeliceSpacing.xxl * 2 + DeliceSpacing.lg)
                RoundedRectangle(cornerRadius: DeliceRadius.sm)
                    .fill(DeliceColors.foreground.opacity(0.08))
                    .frame(height: DeliceSpacing.lg - DeliceSpacing.xs / 2)
                    .padding(.trailing, DeliceSpacing.xxl * 3 + DeliceSpacing.xl)
                RoundedRectangle(cornerRadius: DeliceRadius.sm)
                    .fill(DeliceColors.foreground.opacity(0.08))
                    .frame(height: DeliceSpacing.lg - DeliceSpacing.xs / 2)
                    .padding(.trailing, DeliceSpacing.xxl + DeliceSpacing.sm)
            }
            .padding(.horizontal, DeliceSpacing.lg)
        }
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func errorState(_ err: String) -> some View {
        VStack(spacing: DeliceSpacing.md) {
            Image(systemName: "wifi.exclamationmark")
                .font(DeliceTypography.displayBold(size: 30))
                .foregroundStyle(DeliceColors.mutedFG)
                .accessibilityHidden(true)
            Text(err)
                .font(DeliceTypography.body(size: 15))
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(appString(localized: "common.retry", defaultValue: "Retry")) {
                Task { await viewModel.load() }
            }
            .buttonStyle(DeliceButtonStyle.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

/// Simple horizontal-wrapping chip row. Lightweight version — no need for the
/// generic FlowLayout machinery for a small allergen list.
private struct FlowChips: View {
    let values: [String]
    var body: some View {
        HStack(spacing: DeliceSpacing.sm) {
            ForEach(values, id: \.self) { value in
                Text(value)
                    .font(DeliceTypography.body(size: 12))
                    .padding(.horizontal, DeliceSpacing.md)
                    .padding(.vertical, DeliceSpacing.xs + 1)
                    .background(Capsule().fill(DeliceColors.brandAccent.opacity(0.18)))
            }
        }
    }
}
