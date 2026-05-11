import Foundation

struct ConversionResult: Equatable, Sendable {
    let urls: [String]
    let totalRows: Int
    let validRows: Int
    let duplicatesRemoved: Int
    let invalidRows: Int

    var previewRecords: [TrackURLRecord] {
        urls.enumerated().map { index, url in
            TrackURLRecord(position: index + 1, url: url)
        }
    }

    var exportedText: String {
        urls.joined(separator: "\n")
    }
}
