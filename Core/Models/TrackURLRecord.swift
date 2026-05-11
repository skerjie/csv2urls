import Foundation

struct TrackURLRecord: Identifiable, Hashable, Sendable {
    let position: Int
    let url: String

    var id: Int {
        position
    }
}
