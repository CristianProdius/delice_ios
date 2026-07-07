import SwiftUI
import DesignSystem
import Networking
import AppCore

public struct ShopListView: View {
    @Bindable var viewModel: ShopViewModel
    public var onSelect: (ProductSummary) -> Void
    public var onCartTap: () -> Void

    @Environment(CartStore.self) private var cart
    @Environment(SessionStore.self) private var session

    public init(viewModel: ShopViewModel,
                onSelect: @escaping (ProductSummary) -> Void,
                onCartTap: @escaping () -> Void = {}) {
        self.viewModel = viewModel
        self.onSelect = onSelect
        self.onCartTap = onCartTap
    }

    public var body: some View {
        GeometryReader { proxy in
            let availableWidth = proxy.size.width
            let cardWidth = max(140, (availableWidth - DeliceSpacing.lg * 2 - DeliceSpacing.md) / 2)

            ScrollView {
                VStack(alignment: .leading, spacing: DeliceSpacing.lg) {
                    PageHeader(
                        title: appString(localized: "tab.shop", defaultValue: "Shop"),
                        subtitle: appString(localized: "shop.headerSubtitle",
                                          defaultValue: "Crafted in small batches"),
                        avatarInitials: session.user?.initials,
                        avatarImageURL: session.user?.imageURL
                    ) {
                        HeaderIconButton(
                            systemName: "bag.fill",
                            badgeCount: cart.totalQuantity,
                            accessibilityLabel: appString(localized: "shop.cart",
                                                       defaultValue: "Cart"),
                            action: onCartTap
                        )
                    }
                    .padding(.top, DeliceSpacing.md)

                    if let err = viewModel.errorMessage, viewModel.products.isEmpty {
                        errorState(err)
                    } else if viewModel.products.isEmpty {
                        // Skeletons render immediately on first appear — don't wait for
                        // isLoading to flip, so the empty frame between init and task is hidden.
                        skeletonGrid(cardWidth: cardWidth)
                    } else {
                        gridContent {
                            ForEach(viewModel.products) { product in
                                Button { onSelect(product) } label: {
                                    ProductCardView(product: product, width: cardWidth)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(.horizontal, DeliceSpacing.lg)
                .padding(.bottom, DeliceSpacing.lg)
                .frame(maxWidth: .infinity)
            }
            .background(DeliceColors.background.ignoresSafeArea())
            #if os(iOS)
            .toolbar(.hidden, for: .navigationBar)
            #endif
            .refreshable { await viewModel.loadProducts() }
            .task { if viewModel.products.isEmpty { await viewModel.loadProducts() } }
        }
    }

    @ViewBuilder
    private func gridContent<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: DeliceSpacing.md),
                GridItem(.flexible(), spacing: DeliceSpacing.md)
            ],
            spacing: DeliceSpacing.md
        ) {
            content()
        }
    }

    private func skeletonGrid(cardWidth: CGFloat) -> some View {
        gridContent {
            ForEach(0..<6, id: \.self) { _ in
                RoundedRectangle(cornerRadius: DeliceRadius.xl)
                    .fill(DeliceColors.cardSurface)
                    .aspectRatio(0.78, contentMode: .fit)
                    .frame(width: cardWidth)
            }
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
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(appString(localized: "common.retry", defaultValue: "Retry")) {
                Task { await viewModel.loadProducts() }
            }
            .buttonStyle(DeliceButtonStyle.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, DeliceSpacing.xxl)
    }
}
