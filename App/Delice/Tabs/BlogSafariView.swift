import SwiftUI
#if canImport(SafariServices) && canImport(UIKit)
import SafariServices
import UIKit
#endif

/// SwiftUI wrapper around SFSafariViewController used to present blog posts
/// from delice.academy inline. Mirrors the in-app browser behaviour used by
/// ShopFeature's SafariView so blog reads stay in the app context.
struct BlogSafariView: View {
    let url: URL

    var body: some View {
        #if canImport(SafariServices) && canImport(UIKit)
        SafariRepresentable(url: url).ignoresSafeArea()
        #else
        VStack(spacing: 12) {
            Text("Open in browser")
            Link(url.absoluteString, destination: url)
        }
        #endif
    }
}

#if canImport(SafariServices) && canImport(UIKit)
private struct SafariRepresentable: UIViewControllerRepresentable {
    let url: URL
    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        config.barCollapsingEnabled = true
        return SFSafariViewController(url: url, configuration: config)
    }
    func updateUIViewController(_ vc: SFSafariViewController, context: Context) {}
}
#endif
