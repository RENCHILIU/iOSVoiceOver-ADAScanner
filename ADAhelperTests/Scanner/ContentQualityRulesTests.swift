import XCTest
@testable import ADAhelper

final class ContentQualityRulesTests: XCTestCase {
    func testPlaceholderAsOnlyLabelFlagsTextField() {
        let element = CollectedElementFactory.textField(label: nil, placeholder: "Email")

        let issues = ContentQualityRules.placeholderAsOnlyLabel.evaluate(elements: [element])

        XCTAssertEqual(issues.map(\.ruleId), ["placeholder_as_only_label"])
    }
}
