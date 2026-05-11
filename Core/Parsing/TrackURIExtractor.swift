import Foundation

struct TrackURIExtractor: Sendable {
    private static let prefix = "spotify:track:"

    func extractTrackID(from rawValue: String?) -> String? {
        guard let rawValue else {
            return nil
        }

        let trimmedValue = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedValue.isEmpty else {
            return nil
        }

        guard trimmedValue.hasPrefix(Self.prefix) else {
            return nil
        }

        let trackID = String(trimmedValue.dropFirst(Self.prefix.count))

        guard !trackID.isEmpty else {
            return nil
        }

        guard trackID.rangeOfCharacter(from: .whitespacesAndNewlines) == nil else {
            return nil
        }

        guard !trackID.contains(":") else {
            return nil
        }

        return trackID
    }
}
