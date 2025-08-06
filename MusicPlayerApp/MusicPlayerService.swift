import Foundation
import AVFoundation
import Combine

// The Singleton Service
class MusicPlayerService {
    
    static let shared = MusicPlayerService()
    
    @Published private(set) var currentSong: Song?
    @Published private(set) var playbackState: PlaybackState = .stopped
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var currentSongDuration: TimeInterval = 0

    private var player: AVPlayer?
    private var queue: [Song] = []
    private var currentIndex: Int = -1
    
    private var timeObserverToken: Any?
    private var playerItemStatusCancellable: AnyCancellable?
    private var playerDidFinishCancellable: AnyCancellable?

    private init() {
        setupAudioSession()
        setupPlayerEndObserver()
    }
    
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        } catch {
            print("Failed to set up audio session: \(error.localizedDescription)")
        }
    }
    
    func loadQueue(songs: [Song]) {
        self.queue = songs
    }

    func reorderQueue(from source: IndexSet, to destination: Int) {
        queue.move(fromOffsets: source, toOffset: destination)
    }
    
    func playTrack(at index: Int) {
        guard index >= 0 && index < queue.count else { return }
        
        currentIndex = index
        let song = queue[index]
        currentSong = song
        playbackState = .loading
        
        // For actual playback, we use a placeholder remote URL.
        // In a real app, `song.sourceURL` would be used.
        guard let url = URL(string: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3") else { return }
        let playerItem = AVPlayerItem(url: url)
        
        player?.pause()
        player = AVPlayer(playerItem: playerItem)
        
        playerItemStatusCancellable = playerItem.publisher(for: \.status)
            .sink { [weak self] status in
                if status == .readyToPlay {
                    self?.currentSongDuration = playerItem.duration.seconds
                    self?.play()
                    self?.addPeriodicTimeObserver()
                }
            }
    }
    
    func play() {
        guard player?.currentItem != nil else { return }
        player?.play()
        playbackState = .playing
    }
    
    func pause() {
        player?.pause()
        playbackState = .paused
    }
    
    func skipToNext() {
        guard !queue.isEmpty else { return }
        let nextIndex = (currentIndex + 1) % queue.count
        playTrack(at: nextIndex)
    }
    
    func skipToPrevious() {
        guard !queue.isEmpty else { return }
        let prevIndex = (currentIndex - 1 + queue.count) % queue.count
        playTrack(at: prevIndex)
    }
    
    private func addPeriodicTimeObserver() {
        removePeriodicTimeObserver()
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))
        timeObserverToken = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            self?.currentTime = time.seconds
        }
    }
    
    private func removePeriodicTimeObserver() {
        if let token = timeObserverToken {
            player?.removeTimeObserver(token)
            timeObserverToken = nil
        }
    }
    
    private func setupPlayerEndObserver() {
        playerDidFinishCancellable = NotificationCenter.default.publisher(for: .AVPlayerItemDidPlayToEndTime)
            .sink { [weak self] _ in
                self?.skipToNext()
            }
    }
}
