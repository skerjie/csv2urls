import Foundation

struct SpotifyURLBuilder: Sendable {
    func makeTrackURL(fromTrackID trackID: String) -> String {
        "https://open.spotify.com/track/\(trackID)"
    }
}
