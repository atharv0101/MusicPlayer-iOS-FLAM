import Foundation
import Combine
import SwiftUI

class MusicPlayerViewModel: ObservableObject {
    
    @Published var playlist: [Song] = []
    @Published var currentSongTitle: String = "No Song Playing"
    @Published var currentSongArtist: String = "Select a song from the playlist"
    @Published var isPlaying: Bool = false
    @Published var playbackProgress: Double = 0.0
    @Published var currentTimeText: String = "0:00"
    @Published var durationText: String = "0:00"
    @Published var isLoading: Bool = true
    
    private let playerService = MusicPlayerService.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        loadSongs()
        setupSubscriptions()
    }
    
    private func loadSongs() {
        isLoading = true
        let localSource = LocalMusicSource()
        let spotifySource = SpotifyMusicSource()
        
        Publishers.Merge(localSource.fetchSongs(), spotifySource.fetchSongs())
            .collect()
            .map { $0.flatMap { $0 } }
            .receive(on: DispatchQueue.main)
            .sink(receiveCompletion: { [weak self] completion in
                if case .failure(let error) = completion {
                    print("Error loading songs: \(error)")
                }
                self?.isLoading = false
            }, receiveValue: { [weak self] allSongs in
                self?.playlist = allSongs
                self?.playerService.loadQueue(songs: allSongs)
            })
            .store(in: &cancellables)
    }
    
    private func setupSubscriptions() {
        playerService.$currentSong
            .receive(on: DispatchQueue.main)
            .sink { [weak self] song in
                self?.currentSongTitle = song?.title ?? "No Song Playing"
                self?.currentSongArtist = song?.artist ?? "Select a song"
            }
            .store(in: &cancellables)
        
        playerService.$playbackState
            .receive(on: DispatchQueue.main)
            .map { $0 == .playing }
            .assign(to: \.isPlaying, on: self)
            .store(in: &cancellables)
            
        // Correctly subscribe to the service's @Published properties using '$'
        playerService.$currentTime
            .combineLatest(playerService.$currentSongDuration)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] time, duration in
                guard let self = self else { return }
                self.currentTimeText = self.formatTime(time)
                self.durationText = self.formatTime(duration)
                self.playbackProgress = duration > 0 ? time / duration : 0.0
            }
            .store(in: &cancellables)
    }
    
    func selectTrack(song: Song) {
        if let index = playlist.firstIndex(of: song) {
            playerService.playTrack(at: index)
        }
    }
    
    func playPauseTapped() {
        if isPlaying {
            playerService.pause()
        } else {
            if playerService.currentSong == nil, let firstSong = playlist.first {
                selectTrack(song: firstSong)
            } else {
                playerService.play()
            }
        }
    }
    
    func nextButtonTapped() {
        playerService.skipToNext()
    }
    
    func previousButtonTapped() {
        playerService.skipToPrevious()
    }
    
    func moveTrack(from source: IndexSet, to destination: Int) {
        playlist.move(fromOffsets: source, toOffset: destination)
        playerService.reorderQueue(from: source, to: destination)
    }

    private func formatTime(_ timeInterval: TimeInterval) -> String {
        guard !timeInterval.isNaN && !timeInterval.isInfinite else { return "0:00" }
        let minutes = Int(timeInterval) / 60
        let seconds = Int(timeInterval) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
