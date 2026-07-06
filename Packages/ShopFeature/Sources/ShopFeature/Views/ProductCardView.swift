import SwiftUI
import DesignSystem
import Networking

public struct ProductCardView: View {
    let product: ProductSummary
    let width: CGFloat?

    public init(product: ProductSummary, width: CGFloat? = nil) {
        self.product = product
        self.width = width
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                AsyncImage(url: product.imageURL) { phase in
                    Group {
                        switch phase {
                        case .success(let img):
                            img.resizable().scaledToFill()
                        case .empty, .failure:
                            LinearGradient(
                                colors: [DeliceColors.brandPrimary.opacity(0.6), DeliceColors.brandPrimary],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                            .overlay(
                                Image(systemName: "bag.fill")
                                    .font(DeliceTypography.displayBold(size: 30))
                                    .foregroundStyle(.white.opacity(0.22))
                            )
                        @unknown default: DeliceColors.cardSurface
                        }
                    }
                }
                .frame(width: imageDimension, height: imageDimension)
                .clipped()

                HStack {
                    availabilityBadge
                    Spacer()
                    if product.featured {
                        Text(appString(localized: "shop.featured",
                                    defaultValue: "FEATURED"))
                            .font(DeliceTypography.bodySemibold(size: 9))
                            .tracking(0.5)
                            .foregroundStyle(DeliceColors.brandPrimaryText)
                            .padding(.horizontal, 7).padding(.vertical, 4)
                            .background(Capsule().fill(DeliceColors.background.opacity(0.95)))
                            .overlay(
                                Capsule().strokeBorder(DeliceColors.brandAccent.opacity(0.55), lineWidth: 1)
                            )
                    }
                }
                .padding(8)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(product.name)
                    .font(DeliceTypography.displayBold(size: 14))
                    .foregroundStyle(DeliceColors.foreground)
                    .lineLimit(2)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)

                if let desc = product.shortDescription {
                    Text(desc)
                        .font(DeliceTypography.body(size: 11))
                        .foregroundStyle(DeliceColors.secondaryFG)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                HStack(alignment: .firstTextBaseline) {
                    Text(formattedPrice)
                        .font(DeliceTypography.displayBold(size: 16))
                        .foregroundStyle(DeliceColors.brandPrimaryText)
                        .monospacedDigit()
                    Spacer()
                    if let grams = product.weightGrams {
                        Text("\(grams)g")
                            .font(DeliceTypography.body(size: 11))
                            .foregroundStyle(DeliceColors.mutedFG)
                            .monospacedDigit()
                    }
                }
                .padding(.top, 2)
            }
            .padding(DeliceSpacing.md)
        }
        .background(DeliceColors.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: DeliceRadius.xl))
        .overlay(
            RoundedRectangle(cornerRadius: DeliceRadius.xl)
                .strokeBorder(DeliceColors.foreground.opacity(0.06), lineWidth: 1)
        )
        .deliceCardShadow()
        .frame(width: width)
    }

    private var imageDimension: CGFloat? {
        // When an explicit width is supplied (from the grid), use it as the square image side.
        // When unset (preview / standalone), fall back to nil so the image sizes to its parent.
        width
    }

    private var formattedPrice: String {
        product.price.formatted(.currency(code: product.currency).precision(.fractionLength(0...2)))
    }

    @ViewBuilder
    private var availabilityBadge: some View {
        let (label, dot) = availabilityDisplay
        HStack(spacing: 4) {
            Circle().fill(dot).frame(width: 5, height: 5)
            Text(label)
                .font(DeliceTypography.bodySemibold(size: 9))
                .foregroundStyle(DeliceColors.brandPrimaryText)
                .tracking(0.4)
        }
        .padding(.horizontal, 7).padding(.vertical, 4)
        .background(Capsule().fill(DeliceColors.background.opacity(0.95)))
        .overlay(Capsule().strokeBorder(DeliceColors.foreground.opacity(0.10), lineWidth: 1))
    }

    private var availabilityDisplay: (String, Color) {
        switch product.availability {
        case .inStock:    return ("IN STOCK", DeliceColors.skillLevelBeginner)
        case .lowStock:   return ("LOW STOCK", DeliceColors.skillLevelIntermediate)
        case .outOfStock: return ("SOLD OUT", DeliceColors.skillLevelAdvanced)
        case .preorder:   return ("PREORDER", DeliceColors.brandAccent)
        }
    }
}
