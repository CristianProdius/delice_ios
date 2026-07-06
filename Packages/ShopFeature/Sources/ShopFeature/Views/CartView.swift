import SwiftUI
import DesignSystem
import AppCore
import Networking

/// In-app cart sheet. Presented from the Shop tab via the bag icon in the
/// PageHeader. Final payment is handed off to `delice.academy/checkout` via
/// `SFSafariViewController` with the cart pre-loaded as a `items=slug:qty`
/// URL query (App Store policy: physical goods cannot use StoreKit IAP).
public struct CartView: View {
    @Bindable var cart: CartStore
    var onClose: () -> Void

    @State private var showCheckout: Bool = false

    public init(cart: CartStore, onClose: @escaping () -> Void = {}) {
        self.cart = cart
        self.onClose = onClose
    }

    public var body: some View {
        NavigationStack {
            content
                .background(DeliceColors.background.ignoresSafeArea())
                .navigationTitle(appString(localized: "cart.title", defaultValue: "Cart"))
                #if os(iOS)
                .navigationBarTitleDisplayMode(.inline)
                #endif
                .toolbar {
                    #if os(iOS)
                    ToolbarItem(placement: .topBarTrailing) {
                        closeButton
                    }
                    #else
                    ToolbarItem(placement: .automatic) {
                        closeButton
                    }
                    #endif
                }
                .sheet(isPresented: $showCheckout) {
                    if let url = cart.checkoutURL() {
                        SafariView(url: url)
                    }
                }
        }
    }

    private var closeButton: some View {
        Button { onClose() } label: {
            Image(systemName: "xmark.circle.fill")
                .font(DeliceTypography.bodySemibold(size: 20))
                .foregroundStyle(DeliceColors.mutedFG)
        }
        .accessibilityLabel(Text(appString(localized: "common.close", defaultValue: "Close")))
    }

    @ViewBuilder
    private var content: some View {
        if cart.isEmpty {
            emptyState
        } else {
            VStack(spacing: 0) {
                ScrollView {
                    LazyVStack(spacing: DeliceSpacing.sm) {
                        ForEach(cart.lines) { line in
                            CartLineRow(line: line, cart: cart)
                        }
                    }
                    .padding(DeliceSpacing.lg)
                }
                summary
            }
        }
    }

    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: DeliceSpacing.md) {
            Image(systemName: "bag")
                .font(DeliceTypography.displayBold(size: 30))
                .foregroundStyle(DeliceColors.brandAccent)
                .accessibilityHidden(true)
            Text(appString(localized: "cart.emptyTitle", defaultValue: "Your cart is empty"))
                .font(DeliceTypography.displayBold(size: 22))
                .foregroundStyle(DeliceColors.brandPrimaryText)
            Text(appString(localized: "cart.emptyBody",
                        defaultValue: "Browse the shop and add some chocolate to get started."))
                .font(DeliceTypography.body())
                .foregroundStyle(DeliceColors.secondaryFG)
                .multilineTextAlignment(.center)
            Button(appString(localized: "cart.browseShop", defaultValue: "Browse shop")) {
                onClose()
            }
            .buttonStyle(DeliceButtonStyle.secondary)
            .padding(.top, DeliceSpacing.xs)
        }
        .padding(DeliceSpacing.xxl)
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private var summary: some View {
        VStack(spacing: DeliceSpacing.sm) {
            Divider()
            HStack {
                Text(appString(localized: "cart.subtotal", defaultValue: "Subtotal"))
                    .font(DeliceTypography.body(size: 14))
                    .foregroundStyle(DeliceColors.secondaryFG)
                Spacer()
                Text(cart.subtotal.formatted(.currency(code: cart.currency).precision(.fractionLength(0...2))))
                    .font(DeliceTypography.displayBold(size: 22))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .monospacedDigit()
            }

            Button {
                showCheckout = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "lock.fill")
                        .font(DeliceTypography.bodySemibold(size: 13))
                        .accessibilityHidden(true)
                    Text(appString(localized: "cart.checkout",
                                defaultValue: "Continue to checkout"))
                }
            }
            .buttonStyle(DeliceButtonStyle.primary)

            Text(appString(localized: "cart.checkoutHint",
                        defaultValue: "Secure payment on delice.academy. Opens in an in-app browser."))
                .font(DeliceTypography.body(size: 11))
                .foregroundStyle(DeliceColors.mutedFG)
                .multilineTextAlignment(.center)
        }
        .padding(DeliceSpacing.lg)
        .background(DeliceColors.cardSurface)
    }
}

struct CartLineRow: View {
    let line: CartLine
    @Bindable var cart: CartStore

    var body: some View {
        HStack(spacing: DeliceSpacing.md) {
            AsyncImage(url: line.imageURL) { phase in
                if let img = phase.image { img.resizable().scaledToFill() }
                else { Rectangle().fill(DeliceColors.cardSurface) }
            }
            .frame(width: 64, height: 64)
            .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.md))

            VStack(alignment: .leading, spacing: 4) {
                Text(line.productName)
                    .font(DeliceTypography.bodySemibold(size: 14))
                    .foregroundStyle(DeliceColors.brandPrimaryText)
                    .lineLimit(2)
                Text(line.unitPrice.formatted(.currency(code: line.currency).precision(.fractionLength(0...2))))
                    .font(DeliceTypography.body(size: 12))
                    .foregroundStyle(DeliceColors.mutedFG)
                    .monospacedDigit()

                HStack(spacing: 10) {
                    qtyButton(systemName: "minus") { cart.decrement(line) }
                    Text("\(line.quantity)")
                        .font(DeliceTypography.bodySemibold(size: 14))
                        .foregroundStyle(DeliceColors.brandPrimaryText)
                        .monospacedDigit()
                        .frame(minWidth: 18)
                    qtyButton(systemName: "plus") { cart.increment(line) }
                    Spacer()
                    Button {
                        cart.remove(line)
                    } label: {
                        Image(systemName: "trash")
                            .font(DeliceTypography.bodySemibold(size: 13))
                            .foregroundStyle(DeliceColors.mutedFG)
                            .frame(minWidth: 44, minHeight: 44)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(Text(appString(localized: "cart.remove", defaultValue: "Remove")))
                }
                .padding(.top, 2)
            }
        }
        .padding(DeliceSpacing.md)
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.lg)
                .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
    }

    @ViewBuilder
    private func qtyButton(systemName: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(DeliceTypography.bodySemibold(size: 11))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .frame(width: 24, height: 24)
                .background(Circle().fill(DeliceColors.brandAccent.opacity(0.2)))
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(systemName == "plus"
                                 ? appString(localized: "cart.increment", defaultValue: "Increase quantity")
                                 : appString(localized: "cart.decrement", defaultValue: "Decrease quantity")))
    }
}
