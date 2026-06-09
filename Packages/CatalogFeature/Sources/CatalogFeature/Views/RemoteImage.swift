import SwiftUI
import DesignSystem

struct RemoteImage: View {
    let url: URL?
    let aspectRatio: CGFloat
    var contentMode: ContentMode = .fill

    var body: some View {
        AsyncImage(url: url, transaction: Transaction(animation: .easeOut(duration: 0.25))) { phase in
            switch phase {
            case .empty, .failure:
                Rectangle().fill(DeliceColors.cardSurface)
                    .overlay(Image(systemName: "photo")
                        .foregroundStyle(DeliceColors.mutedFG))
            case .success(let image):
                image.resizable().aspectRatio(contentMode: contentMode)
            @unknown default:
                Rectangle().fill(DeliceColors.cardSurface)
            }
        }
        .aspectRatio(aspectRatio, contentMode: .fit)
        .clipped()
    }
}
