import SwiftUI
import AppCore
import ShopFeature

struct ShopTab: View {
    @Environment(LocaleStore.self) private var locale
    @State private var path = NavigationPath()
    @State private var showCart = false

    enum Destination: Hashable {
        case productDetail(slug: String)
    }

    var body: some View {
        NavigationStack(path: $path) {
            ShopListView(
                viewModel: ShopViewModel(
                    service: ShopService(api: Container.shared.app.api),
                    locale: locale.current.rawValue
                ),
                onSelect: { product in
                    path.append(Destination.productDetail(slug: product.slug))
                },
                onCartTap: { showCart = true }
            )
            .navigationDestination(for: Destination.self) { dest in
                switch dest {
                case .productDetail(let slug):
                    ProductDetailView(viewModel: ProductDetailViewModel(
                        service: ShopService(api: Container.shared.app.api),
                        slug: slug, locale: locale.current.rawValue
                    ))
                }
            }
        }
        .sheet(isPresented: $showCart) {
            CartView(cart: Container.shared.app.cart) {
                showCart = false
            }
        }
    }
}
