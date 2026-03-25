import XCTest
@testable import ADAhelper

final class GroupingRulesTests: XCTestCase {
    func testTooManyDirectChildrenFlags() {
        var elements: [CollectedElement] = [
            CollectedElementFactory.makeElement(
                elementId: "parent", path: "UIView[0]",
                className: "UIView",
                isAccessibilityElement: false,
                parentPath: nil
            ),
        ]

        for i in 0..<12 {
            elements.append(CollectedElementFactory.makeElement(
                elementId: "child\(i)", path: "UIButton[0.\(i)]",
                className: "UIButton",
                accessibilityLabel: "Button \(i)",
                isAccessibilityElement: true,
                parentPath: "UIView[0]"
            ))
        }

        let issues = GroupingRules.tooManyDirectChildren.evaluate(elements: elements)
        XCTAssertEqual(issues.count, 1)
        XCTAssertEqual(issues.first?.ruleId, "too_many_direct_children")
    }

    func testUngroupedLabelTextFieldPairFlags() {
        let elements = [
            CollectedElementFactory.makeElement(
                elementId: "label1", path: "UILabel[0.0]",
                className: "UILabel",
                displayedText: "Email",
                frameInScreen: CGRect(x: 16, y: 100, width: 200, height: 20),
                isAccessibilityElement: false,
                hasVisibleText: true,
                parentPath: "UIView[0]"
            ),
            CollectedElementFactory.makeElement(
                elementId: "field1", path: "UITextField[0.1]",
                className: "UITextField",
                frameInScreen: CGRect(x: 16, y: 120, width: 200, height: 44),
                isAccessibilityElement: true,
                isInteractive: true,
                parentPath: "UIView[0]"
            ),
        ]

        let issues = GroupingRules.ungroupedLabelTextFieldPair.evaluate(elements: elements)
        XCTAssertEqual(issues.count, 1)
        XCTAssertEqual(issues.first?.ruleId, "ungrouped_label_textfield_pair")
    }
}
