import XCTest
@testable import ADAhelper

final class DiscoverabilityRulesTests: XCTestCase {
    func testInteractiveMissingLabelRuleFlagsUnnamedButton() {
        let element = CollectedElementFactory.button(label: nil, isAccessibilityElement: true)

        let issues = DiscoverabilityRules.interactiveMissingLabel.evaluate(elements: [element])

        XCTAssertEqual(issues.map(\.ruleId), ["interactive_missing_label"])
    }
}
