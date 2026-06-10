import Foundation
import Observation
import Networking

/// One line in the shopping cart. Equatable + Codable so it could later be
/// persisted to disk between launches without changing the call sites.
public struct CartLine: Identifiable, Equatable, Sendable, Codable {
    public let id: UUID
    public let productID: String
    public let productName: String
    public let productSlug: String
    public let unitPrice: Double
    public let currency: String
    public let imageURL: URL?
    public var quantity: Int

    public init(id: UUID = UUID(),
                productID: String,
                productName: String,
                productSlug: String,
                unitPrice: Double,
                currency: String,
                imageURL: URL?,
                quantity: Int) {
        self.id = id
        self.productID = productID
        self.productName = productName
        self.productSlug = productSlug
        self.unitPrice = unitPrice
        self.currency = currency
        self.imageURL = imageURL
        self.quantity = quantity
    }

    public var lineTotal: Double { unitPrice * Double(quantity) }
}

/// In-memory shopping cart shared via AppContainer.
///
/// App Store rules forbid using StoreKit IAP for physical goods, so the entire
/// browse + cart + (eventually) shipping flow stays inside the app, while the
/// final payment step is handed off to `delice.academy/checkout` via
/// `SFSafariViewController`. The handoff carries the cart contents in the URL
/// query (`items=slug:qty,slug:qty`) so the web checkout can reconstruct it.
@Observable
public final class CartStore {
    public private(set) var lines: [CartLine] = []

    public init() {}

    public var totalQuantity: Int { lines.reduce(0) { $0 + $1.quantity } }
    public var subtotal: Double { lines.reduce(0) { $0 + $1.lineTotal } }
    /// Currency of the first line — the catalog is currently single-currency,
    /// so this is safe. Falls back to EUR for an empty cart so format calls
    /// against an empty cart still render something sensible.
    public var currency: String { lines.first?.currency ?? "EUR" }
    public var isEmpty: Bool { lines.isEmpty }

    /// Adds the product. If a line for the same productID already exists, the
    /// existing line's quantity is incremented instead of creating a duplicate.
    public func add(_ product: ProductSummary, quantity: Int = 1) {
        if let idx = lines.firstIndex(where: { $0.productID == product.id }) {
            lines[idx].quantity += quantity
        } else {
            lines.append(CartLine(
                productID: product.id,
                productName: product.name,
                productSlug: product.slug,
                unitPrice: product.price,
                currency: product.currency,
                imageURL: product.imageURL,
                quantity: quantity
            ))
        }
    }

    public func increment(_ line: CartLine) {
        if let idx = lines.firstIndex(where: { $0.id == line.id }) {
            lines[idx].quantity += 1
        }
    }

    /// Decrements the line; if the new quantity would drop to zero, the line
    /// is removed entirely so the cart never holds a zero-qty row.
    public func decrement(_ line: CartLine) {
        if let idx = lines.firstIndex(where: { $0.id == line.id }) {
            if lines[idx].quantity > 1 {
                lines[idx].quantity -= 1
            } else {
                lines.remove(at: idx)
            }
        }
    }

    public func remove(_ line: CartLine) {
        lines.removeAll { $0.id == line.id }
    }

    public func clear() {
        lines.removeAll()
    }

    /// Builds the web-checkout handoff URL with the cart pre-loaded as
    /// `items=slug:qty,slug:qty`. Returns `nil` when the cart is empty so
    /// the call site can disable the checkout button cleanly.
    public func checkoutURL(base: String = "https://delice.academy/checkout") -> URL? {
        guard !lines.isEmpty else { return nil }
        let itemParam = lines.map { "\($0.productSlug):\($0.quantity)" }.joined(separator: ",")
        var comps = URLComponents(string: base)
        comps?.queryItems = [URLQueryItem(name: "items", value: itemParam)]
        return comps?.url
    }
}
