import Foundation

protocol CSVTrackImporting: Sendable {
    func importTracks(from url: URL) async throws -> ConversionResult
}
