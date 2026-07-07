import SwiftUI
import AppCore
import ShopFeature
import Networking

struct ShopTab: View {
    @Environment(LocaleStore.self) private var locale
    @Binding var pendingDeepLink: AppDeepLink?
    @State private var path = NavigationPath()
    @State private var showCart = false
    var switchToChat: (AIContext) -> Void

    init(pendingDeepLink: Binding<AppDeepLink?> = .constant(nil),
         switchToChat: @escaping (AIContext) -> Void = { _ in }) {
        self._pendingDeepLink = pendingDeepLink
        self.switchToChat = switchToChat
    }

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
                    ), onAskAI: switchToChat)
                }
            }
            .onAppear { consumePendingDeepLink() }
            .onChange(of: pendingDeepLink) { _, _ in consumePendingDeepLink() }
        }
        .sheet(isPresented: $showCart) {
            CartView(cart: Container.shared.app.cart) {
                showCart = false
            }
        }
    }

    private func consumePendingDeepLink() {
        guard let pendingDeepLink else { return }
        switch pendingDeepLink {
        case .product(let slug):
            path = NavigationPath()
            path.append(Destination.productDetail(slug: slug))
            self.pendingDeepLink = nil
        case .cart:
            showCart = true
            self.pendingDeepLink = nil
        case .course, .lesson:
            break
        }
    }
}
