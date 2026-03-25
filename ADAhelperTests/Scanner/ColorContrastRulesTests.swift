import XCTest
@testable import ADAhelper

final class ColorContrastRulesTests: XCTestCase {
    func testInsufficientContrastFlagsLowRatioText() {
        let element = CollectedElementFactory.makeElement(
            className: "UILabel",
            accessibilityLabel: "Light gray on white",
            displayedText: "Light gray on white",
            isAccessibilityElement: true,
            hasVisibleText: true,
            foregroundColorHex: "#CCCCCC",
            backgroundColorHex: "#FFFFFF"
        )

        let issues = ColorContrastRules.insufficientTextContrast.evaluate(elements: [element])
        XCTAssertEqual(issues.count, 1)
        XCTAssertEqual(issues.first?.ruleId, "insufficient_text_contrast")
    }

    func testSufficientContrastPassesCleanly() {
        let element = CollectedElementFactory.makeElement(
            className: "UILabel",
            accessibilityLabel: "Black on white",
            displayedText: "Black on white",
            isAccessibilityElement: true,
            hasVisibleText: true,
            foregroundColorHex: "#000000",
            backgroundColorHex: "#FFFFFF"
        )

        let issues = ColorContrastRules.insufficientTextContrast.evaluate(elements: [element])
        XCTAssertTrue(issues.isEmpty)
    }

    func testMissingColorInfoFlagsWhenColorUnavailable() {
        let element = CollectedElementFactory.makeElement(
            className: "UILabel",
            accessibilityLabel: "No color info",
            displayedText: "No color info",
            isAccessibilityElement: true,
            hasVisibleText: true,
            foregroundColorHex: nil,
            backgroundColorHex: nil
        )

        let issues = ColorContrastRules.missingColorInfo.evaluate(elements: [element])
        XCTAssertEqual(issues.count, 1)
        XCTAssertEqual(issues.first?.ruleId, "color_info_unavailable")
    }
}
