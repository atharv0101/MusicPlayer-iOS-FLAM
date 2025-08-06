import Foundation

// Corresponds to the root JSON object from the API
struct TopTracksResponse: Codable {
    // This is now optional to handle cases where the API returns "track": null
    let track: [AudioDBTrack]?
}

// Corresponds to a single track object in the JSON array
struct AudioDBTrack: Codable, Identifiable {
    let idTrack: String
    let strTrack: String
    let strArtist: String
    let intDuration: String // Duration is provided as milliseconds in a String
    let strGenre: String?
    
    var id: String { idTrack }
}
