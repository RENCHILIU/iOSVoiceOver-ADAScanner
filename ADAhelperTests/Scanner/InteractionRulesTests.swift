import XCTest
@testable import ADAhelper

final class InteractionRulesTests: XCTestCase {
    func testTapTargetTooSmallFlagsControlBelow44Points() {
        let element = CollectedElementFactory.button(
            label: "Go",
            frame: CGRect(x: 0, y: 0, width: 28, height: 28)
        )

        let issues = InteractionRules.tapTargetTooSmall.evaluate(elements: [element])

        XCTAssertEqual(issues.map(\.ruleId), ["tap_target_too_small"])
    }
}
