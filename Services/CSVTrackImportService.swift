import Foundation
import TabularData

struct CSVTrackImportService: CSVTrackImporting, Sendable {
    private let extractor: TrackURIExtractor
    private let urlBuilder: SpotifyURLBuilder
    private let trackURIColumnName = "Track URI"

    init(
        extractor: TrackURIExtractor = TrackURIExtractor(),
        urlBuilder: SpotifyURLBuilder = SpotifyURLBuilder()
    ) {
        self.extractor = extractor
        self.urlBuilder = urlBuilder
    }

    func importTracks(from url: URL) async throws -> ConversionResult {
        try await Task.detached(priority: .userInitiated) {
            try loadResult(from: url)
        }.value
    }

    private func loadResult(from url: URL) throws -> ConversionResult {
        guard FileManager.default.isReadableFile(atPath: url.path(percentEncoded: false)) else {
            throw ImportFailure.unreadableFile(url.lastPathComponent)
        }

        let frame: DataFrame

        do {
            frame = try DataFrame(
                contentsOfCSVFile: url,
                columns: nil,
                rows: nil,
                types: [trackURIColumnName: .string],
                options: CSVReadingOptions()
            )
        } catch {
            throw ImportFailure.malformedCSV(error.localizedDescription)
        }

        guard frame.containsColumn(trackURIColumnName) else {
            let availableColumns = frame.columns.map(\.name).sorted()
            throw ImportFailure.missingTrackURIColumn(availableColumns: availableColumns)
        }

        var generatedURLs: [String] = []
        var seenURLs = Set<String>()
        var duplicatesRemoved = 0
        var invalidRows = 0

        for row in frame.rows {
            guard let rawTrackURI = row[trackURIColumnName, String.self] else {
                invalidRows += 1
                continue
            }

            guard let trackID = extractor.extractTrackID(from: rawTrackURI) else {
                invalidRows += 1
                continue
            }

            let trackURL = urlBuilder.makeTrackURL(fromTrackID: trackID)

            if seenURLs.insert(trackURL).inserted {
                generatedURLs.append(trackURL)
            } else {
                duplicatesRemoved += 1
            }
        }

        return ConversionResult(
            urls: generatedURLs,
            totalRows: frame.rows.count,
            validRows: generatedURLs.count,
            duplicatesRemoved: duplicatesRemoved,
            invalidRows: invalidRows
        )
    }
}
