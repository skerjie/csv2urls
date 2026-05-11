import XCTest
@testable import CSV2URLs

final class SpotifyURLBuilderTests: XCTestCase {
    func testBuildsExpectedTrackURL() {
        let builder = SpotifyURLBuilder()

        let url = builder.makeTrackURL(fromTrackID: "5ofoB8PFmocBXFBEWVb6Vz")

        XCTAssertEqual(url, "https://open.spotify.com/track/5ofoB8PFmocBXFBEWVb6Vz")
    }
}
