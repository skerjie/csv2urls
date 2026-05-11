import Foundation
import XCTest
@testable import CSV2URLs

final class CSVTrackImportServiceTests: XCTestCase {
    func testImportsTrackURLsFromTrackURIColumn() async throws {
        let csv = """
        Track Name,Track URI,Artist Name
        Track A,spotify:track:0d2mj7p92bZEckjowsc1a4,Artist A
        Track B,spotify:track:5xTpvgLLS9uL93Riwe4otA,Artist B
        """

        let result = try await importCSV(csv)

        XCTAssertEqual(
            result.urls,
            [
                "https://open.spotify.com/track/0d2mj7p92bZEckjowsc1a4",
                "https://open.spotify.com/track/5xTpvgLLS9uL93Riwe4otA"
            ]
        )
        XCTAssertEqual(result.totalRows, 2)
        XCTAssertEqual(result.validRows, 2)
        XCTAssertEqual(result.duplicatesRemoved, 0)
        XCTAssertEqual(result.invalidRows, 0)
    }

    func testSkipsInvalidRowsAndRemovesDuplicates() async throws {
        let csv = """
        Track URI,Track Name
        spotify:track:0d2mj7p92bZEckjowsc1a4,Track A
        spotify:track:0d2mj7p92bZEckjowsc1a4,Track A Duplicate
        invalid-value,Track Broken
        ,Track Empty
        spotify:track:06BRkkaJsqM9i6VZKDvUlK,Track C
        """

        let result = try await importCSV(csv)

        XCTAssertEqual(
            result.urls,
            [
                "https://open.spotify.com/track/0d2mj7p92bZEckjowsc1a4",
                "https://open.spotify.com/track/06BRkkaJsqM9i6VZKDvUlK"
            ]
        )
        XCTAssertEqual(result.totalRows, 5)
        XCTAssertEqual(result.validRows, 2)
        XCTAssertEqual(result.duplicatesRemoved, 1)
        XCTAssertEqual(result.invalidRows, 2)
    }

    func testThrowsMeaningfulErrorWhenTrackURIColumnIsMissing() async {
        let csv = """
        Track Name,Artist Name
        Track A,Artist A
        """

        do {
            _ = try await importCSV(csv)
            XCTFail("Expected missing column error")
        } catch let error as ImportFailure {
            XCTAssertEqual(
                error,
                .missingTrackURIColumn(availableColumns: ["Artist Name", "Track Name"])
            )
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    func testParsesQuotedValuesAndExtraColumns() async throws {
        let csv = """
        "Track URI","Track Name","Album Name"
        "spotify:track:2XdcUAsMCuNMaWLmXIhdjW","Track, With Comma","Album A"
        "spotify:track:5ofoB8PFmocBXFBEWVb6Vz","Track B","Album B"
        """

        let result = try await importCSV(csv)

        XCTAssertEqual(
            result.urls,
            [
                "https://open.spotify.com/track/2XdcUAsMCuNMaWLmXIhdjW",
                "https://open.spotify.com/track/5ofoB8PFmocBXFBEWVb6Vz"
            ]
        )
        XCTAssertEqual(result.invalidRows, 0)
    }

    private func importCSV(_ contents: String) async throws -> ConversionResult {
        let directoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let fileURL = directoryURL.appendingPathComponent("tracks.csv")

        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        try contents.write(to: fileURL, atomically: true, encoding: .utf8)

        defer {
            try? FileManager.default.removeItem(at: directoryURL)
        }

        return try await CSVTrackImportService().importTracks(from: fileURL)
    }
}
