import Foundation

struct Song: Identifiable, Hashable {
    let id: UUID
    let title: String
    let artist: String
    let duration: TimeInterval
    // Note: The sourceURL is a placeholder for this mock.
    let sourceURL: URL
    
    static func == (lhs: Song, rhs: Song) -> Bool {
        lhs.id == rhs.id
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}
