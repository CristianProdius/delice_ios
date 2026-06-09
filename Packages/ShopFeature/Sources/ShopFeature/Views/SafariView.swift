import SwiftUI
#if canImport(SafariServices) && canImport(UIKit)
import SafariServices
import UIKit
#endif

/// SwiftUI wrapper around SFSafariViewController.
/// Presents a web page in an in-app browser that keeps the user in the app context
/// (no Safari handoff). Used by ProductDetailView to open the product page on
/// delice.academy where the actual purchase happens.
struct SafariView: View {
    let url: URL

    var body: some View {
        #if canImport(SafariServices) && canImport(UIKit)
        SafariViewControllerRepresentable(url: url)
            .ignoresSafeArea()
        #else
        VStack(spacing: 12) {
            Text("Open in browser")
            Link(url.absoluteString, destination: url)
        }
        #endif
    }
}

#if canImport(SafariServices) && canImport(UIKit)
private struct SafariViewControllerRepresentable: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = false
        config.barCollapsingEnabled = true
        let vc = SFSafariViewController(url: url, configuration: config)
        // Tint the Done button and progress bar with the brand brown via system tint.
        // SFSafariViewController preserves the user's web cookies, so a returning
        // delice.academy customer stays logged in.
        return vc
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}
#endif
