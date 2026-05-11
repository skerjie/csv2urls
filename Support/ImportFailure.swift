import Foundation

enum ImportFailure: LocalizedError, Equatable, Sendable {
    case unreadableFile(String)
    case malformedCSV(String)
    case missingTrackURIColumn(availableColumns: [String])

    var errorDescription: String? {
        switch self {
        case .unreadableFile(let fileName):
            return "The file \(fileName) could not be read."
        case .malformedCSV(let message):
            return "The CSV file could not be parsed. \(message)"
        case .missingTrackURIColumn(let availableColumns):
            let columnsText = availableColumns.isEmpty ? "No columns were detected." : availableColumns.joined(separator: ", ")
            return "Required column \"Track URI\" is missing. Available columns: \(columnsText)"
        }
    }

    var recoverySuggestion: String? {
        switch self {
        case .unreadableFile:
            return "Choose another CSV file and make sure Finder has read access."
        case .malformedCSV:
            return "Verify that the file is a valid CSV export with a header row."
        case .missingTrackURIColumn:
            return "Export the playlist again and make sure the CSV contains a column named exactly \"Track URI\"."
        }
    }
}
