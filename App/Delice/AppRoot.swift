import SwiftUI

struct AppRoot: View {
    var body: some View {
        VStack(spacing: 16) {
            Text("Delice")
                .font(.largeTitle)
            Text("Coming soon")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    AppRoot()
}
