import Foundation
import Combine

// The Unified Interface (Strategy Protocol)
protocol MusicSource {
    func fetchSongs() -> AnyPublisher<[Song], Error>
}

// A real network implementation of the MusicSource protocol
struct TheAudioDBMusicSource: MusicSource {
    
    let artistName: String
    
    func fetchSongs() -> AnyPublisher<[Song], Error> {
        // 1. Create the URL for the API endpoint
        let formattedArtistName = artistName.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let url = URL(string: "https://www.theaudiodb.com/api/v1/json/2/track-top10.php?s=\(formattedArtistName)") else {
            return Fail(error: URLError(.badURL)).eraseToAnyPublisher()
        }
        
        // 2. Create the data task publisher
        return URLSession.shared.dataTaskPublisher(for: url)
            // 3. Get the data from the result
            .map(\.data)
            // 4. Decode the JSON into our Codable structs
            .decode(type: TopTracksResponse.self, decoder: JSONDecoder())
            // 5. Map the array of AudioDBTrack objects to our app's [Song] model
            .map { response in
                // Safely handle the optional track array. If it's nil, use an empty one.
                let tracks = response.track ?? []
                
                return tracks.map { apiTrack -> Song in
                    // Convert duration from milliseconds string to seconds double
                    let durationInSeconds = (Double(apiTrack.intDuration) ?? 0) / 1000
                    
                    // The API doesn't provide streamable audio URLs,
                    // so we use a placeholder for actual playback.
                    let placeholderStreamURL = URL(string: "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3")!
                    
                    return Song(
                        id: UUID(),
                        title: apiTrack.strTrack,
                        artist: apiTrack.strArtist,
                        duration: durationInSeconds,
                        sourceURL: placeholderStreamURL
                    )
                }
            }
            // 6. Move the work to the main thread before it's delivered to the UI
            .receive(on: DispatchQueue.main)
            // 7. Erase the type to AnyPublisher to match the protocol
            .eraseToAnyPublisher()
    }
}
