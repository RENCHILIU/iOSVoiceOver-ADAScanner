import XCTest
@testable import ADAhelper

final class ReportEncodingTests: XCTestCase {
    func testJSONEncoderIncludesSessionSummaryAndIssues() throws {
        let session = ScanSession.fixture(issueCount: 2)

        let data = try JSONReportEncoder().encode(session: session)
        let json = try XCTUnwrap(String(data: data, encoding: .utf8))

        XCTAssertTrue(json.contains("\"issues\""))
        XCTAssertTrue(json.contains("\"summary\""))
    }

    func testHTMLRendererPrintsSeverityCardsAndIssueRows() {
        let html = HTMLReportRenderer().render(session: .fixture(issueCount: 2))

        XCTAssertTrue(html.contains("High"))
        XCTAssertTrue(html.contains("interactive_missing_label"))
    }
}
