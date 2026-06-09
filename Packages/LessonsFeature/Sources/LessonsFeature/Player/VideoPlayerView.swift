#if canImport(AVKit)
import SwiftUI
import AVKit
import Combine

public struct VideoPlayerView: View {
    let url: URL
    /// Fires roughly every second of real playback with current floor seconds.
    public var onProgress: ((_ currentSeconds: Int, _ totalSeconds: Int) -> Void)?
    public var onEnded: (() -> Void)?

    @State private var player: AVPlayer
    @State private var timeObserver: Any?
    @State private var endObserver: AnyCancellable?

    public init(url: URL,
                onProgress: ((_ currentSeconds: Int, _ totalSeconds: Int) -> Void)? = nil,
                onEnded: (() -> Void)? = nil) {
        self.url = url
        self.onProgress = onProgress
        self.onEnded = onEnded
        _player = State(initialValue: AVPlayer(url: url))
    }

    public var body: some View {
        VideoPlayer(player: player)
            .onAppear {
                addObservers()
                player.play()
            }
            .onDisappear { removeObservers() }
    }

    private func addObservers() {
        let interval = CMTime(seconds: 1, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
            let current = Int(time.seconds.rounded(.down))
            let total = Int(player.currentItem?.duration.seconds.rounded(.down) ?? 0)
            onProgress?(current, total)
        }
        endObserver = NotificationCenter.default
            .publisher(for: .AVPlayerItemDidPlayToEndTime, object: player.currentItem)
            .sink { _ in onEnded?() }
    }

    private func removeObservers() {
        if let observer = timeObserver { player.removeTimeObserver(observer) }
        timeObserver = nil
        endObserver?.cancel(); endObserver = nil
        player.pause()
    }
}
#endif
