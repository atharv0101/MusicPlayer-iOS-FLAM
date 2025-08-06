import Foundation
import Combine

// The Strategy Protocol
protocol MusicSource {
    func fetchSongs() -> AnyPublisher<[Song], Error>
}

// Concrete Strategy 1: Local Files (Mock)
struct LocalMusicSource: MusicSource {
    func fetchSongs() -> AnyPublisher<[Song], Error> {
        let localSongs: [Song] = [
            .init(id: UUID(), title: "Sunrise Melodies", artist: "Local Artist", duration: 185, sourceURL: URL(fileURLWithPath: "track1.mp3")),
            .init(id: UUID(), title: "City Night Lights", artist: "Local Artist", duration: 210, sourceURL: URL(fileURLWithPath: "track2.mp3")),
            .init(id: UUID(), title: "Ocean Breeze", artist: "Local Artist", duration: 245, sourceURL: URL(fileURLWithPath: "track3.mp3"))
        ]
        
        return Future<[Song], Error> { promise in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                promise(.success(localSongs))
            }
        }.eraseToAnyPublisher()
    }
}

// Concrete Strategy 2: Spotify (Mock)
struct SpotifyMusicSource: MusicSource {
    func fetchSongs() -> AnyPublisher<[Song], Error> {
        let spotifySongs: [Song] = [
            .init(id: UUID(), title: "Starlight Echo", artist: "StreamKing", duration: 202, sourceURL: URL(string: "https://example.com/stream1.mp3")!),
            .init(id: UUID(), title: "Digital Dreams", artist: "StreamKing", duration: 180, sourceURL: URL(string: "https://example.com/stream2.mp3")!),
            .init(id: UUID(), title: "Future Funk", artist: "StreamKing", duration: 220, sourceURL: URL(string: "https://example.com/stream3.mp3")!)
        ]
        
        return Future<[Song], Error> { promise in
            print("Fetching songs from Mock Spotify API...")
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                print("... Mock Spotify songs fetched.")
                promise(.success(spotifySongs))
            }
        }.eraseToAnyPublisher()
    }
}
