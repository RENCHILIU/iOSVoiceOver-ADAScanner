import XCTest
@testable import ADAhelper

final class SemanticsRulesTests: XCTestCase {
    func testDuplicateSiblingLabelsFlagsRepeatedButtons() {
        let elements = CollectedElementFactory.siblingButtons(labels: ["Edit", "Edit"])

        let issues = SemanticsRules.duplicateSiblingLabels.evaluate(elements: elements)

        XCTAssertEqual(issues.count, 2)
    }
}
