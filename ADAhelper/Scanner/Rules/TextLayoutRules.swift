import Foundation

enum TextLayoutRules {
    static let textClipped = StaticAccessibilityRule(ruleId: "text_clipped") { screen in
        screen.elements.compactMap { element in
            guard element.hasVisibleText,
                  element.textClipped else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "text_clipped",
                severity: .high,
                category: .textLayout,
                element: element,
                message: "Visible text appears to be clipped or truncated.",
                suggestion: "Allow the text view to grow or revise constraints to avoid clipping."
            )
        }
    }

    static let dynamicTypeRisk = StaticAccessibilityRule(ruleId: "dynamic_type_risk") { screen in
        screen.elements.compactMap { element in
            guard element.hasVisibleText,
                  RuleHelpers.supportsDynamicTypeCheck(for: element),
                  !element.adjustsFontForContentSizeCategory else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "dynamic_type_risk",
                severity: .medium,
                category: .textLayout,
                element: element,
                message: "Text element does not opt into Dynamic Type scaling.",
                suggestion: "Use preferred fonts and enable adjustsFontForContentSizeCategory."
            )
        }
    }

    static let overlappingContentRisk = StaticAccessibilityRule(ruleId: "overlapping_content_risk") { screen in
        let visibleTextElements = screen.elements.filter { $0.isVisible && $0.hasVisibleText }

        return visibleTextElements.compactMap { element in
            let hasOverlap = visibleTextElements.contains { other in
                guard other.elementId != element.elementId,
                      other.parentPath == element.parentPath else {
                    return false
                }

                return element.frameInScreen.intersects(other.frameInScreen)
            }

            guard hasOverlap else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "overlapping_content_risk",
                severity: .low,
                category: .textLayout,
                element: element,
                message: "Sibling text content overlaps on screen.",
                suggestion: "Review layout constraints and spacing to prevent overlapping content."
            )
        }
    }

    static let all: [any AccessibilityRule] = [
        textClipped,
        dynamicTypeRisk,
        overlappingContentRisk,
    ]
}
