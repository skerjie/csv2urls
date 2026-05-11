import XCTest
@testable import CSV2URLs

final class TrackURIExtractorTests: XCTestCase {
    private let extractor = TrackURIExtractor()

    func testExtractsTrackIDFromValidURI() {
        let trackID = extractor.extractTrackID(from: "spotify:track:0d2mj7p92bZEckjowsc1a4")

        XCTAssertEqual(trackID, "0d2mj7p92bZEckjowsc1a4")
    }

    func testReturnsNilForEmptyValue() {
        XCTAssertNil(extractor.extractTrackID(from: ""))
        XCTAssertNil(extractor.extractTrackID(from: nil))
    }

    func testReturnsNilForWrongPrefix() {
        XCTAssertNil(extractor.extractTrackID(from: "spotify:album:0d2mj7p92bZEckjowsc1a4"))
    }

    func testReturnsNilWhenValueContainsExtraSegments() {
        XCTAssertNil(extractor.extractTrackID(from: "spotify:track:0d2mj7p92bZEckjowsc1a4:extra"))
    }

    func testTrimsSurroundingWhitespace() {
        let trackID = extractor.extractTrackID(from: "  spotify:track:5xTpvgLLS9uL93Riwe4otA \n")

        XCTAssertEqual(trackID, "5xTpvgLLS9uL93Riwe4otA")
    }
}
