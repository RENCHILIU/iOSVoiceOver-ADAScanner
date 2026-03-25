import XCTest
@testable import ADAhelper

final class NavigationOrderRulesTests: XCTestCase {
    func testUnexpectedReadingOrderFlagsReversedElements() {
        let elements = [
            CollectedElementFactory.makeElement(
                elementId: "btn1", path: "UIButton[0.0]",
                className: "UIButton",
                accessibilityLabel: "First",
                frameInScreen: CGRect(x: 0, y: 100, width: 100, height: 44),
                isAccessibilityElement: true,
                parentPath: "UIView[0]"
            ),
            CollectedElementFactory.makeElement(
                elementId: "btn2", path: "UIButton[0.1]",
                className: "UIButton",
                accessibilityLabel: "Second",
                frameInScreen: CGRect(x: 0, y: 20, width: 100, height: 44),
                isAccessibilityElement: true,
                parentPath: "UIView[0]"
            ),
        ]

        let issues = NavigationOrderRules.unexpectedReadingOrder.evaluate(elements: elements)
        XCTAssertEqual(issues.count, 1)
        XCTAssertEqual(issues.first?.ruleId, "unexpected_reading_order")
    }

    func testCorrectOrderProducesNoIssues() {
        let elements = [
            CollectedElementFactory.makeElement(
                elementId: "btn1", path: "UIButton[0.0]",
                className: "UIButton",
                accessibilityLabel: "First",
                frameInScreen: CGRect(x: 0, y: 20, width: 100, height: 44),
                isAccessibilityElement: true,
                parentPath: "UIView[0]"
            ),
            CollectedElementFactory.makeElement(
                elementId: "btn2", path: "UIButton[0.1]",
                className: "UIButton",
                accessibilityLabel: "Second",
                frameInScreen: CGRect(x: 0, y: 100, width: 100, height: 44),
                isAccessibilityElement: true,
                parentPath: "UIView[0]"
            ),
        ]

        let issues = NavigationOrderRules.unexpectedReadingOrder.evaluate(elements: elements)
        XCTAssertTrue(issues.isEmpty)
    }

    func testOffscreenElementFlagged() {
        let element = CollectedElementFactory.makeElement(
            className: "UIButton",
            accessibilityLabel: "Hidden",
            frameInScreen: CGRect(x: -500, y: -500, width: 44, height: 44),
            isAccessibilityElement: true
        )

        let issues = NavigationOrderRules.accessibleElementOffscreen.evaluate(elements: [element])
        XCTAssertEqual(issues.count, 1)
        XCTAssertEqual(issues.first?.ruleId, "accessible_element_offscreen")
    }
}
