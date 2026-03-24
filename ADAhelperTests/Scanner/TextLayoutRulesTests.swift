import XCTest
@testable import ADAhelper

final class TextLayoutRulesTests: XCTestCase {
    func testTextClippedFlagsTruncatedLabelFrame() {
        let element = CollectedElementFactory.label(
            text: "Long headline",
            frame: CGRect(x: 0, y: 0, width: 80, height: 20),
            textClipped: true
        )

        let issues = TextLayoutRules.textClipped.evaluate(elements: [element])

        XCTAssertEqual(issues.map(\.ruleId), ["text_clipped"])
    }
}
