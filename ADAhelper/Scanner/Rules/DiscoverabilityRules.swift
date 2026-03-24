import Foundation

enum DiscoverabilityRules {
    static let interactiveMissingAccessibilityElement = StaticAccessibilityRule(
        ruleId: "interactive_missing_accessibility_element"
    ) { screen in
        screen.elements.compactMap { element in
            guard RuleHelpers.isInteractive(element),
                  element.isVisible,
                  !element.isAccessibilityElement else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "interactive_missing_accessibility_element",
                severity: .high,
                category: .discoverability,
                element: element,
                message: "Interactive element is not exposed as an accessibility element.",
                suggestion: "Set isAccessibilityElement to true or expose an accessible child element."
            )
        }
    }

    static let interactiveMissingLabel = StaticAccessibilityRule(
        ruleId: "interactive_missing_label"
    ) { screen in
        screen.elements.compactMap { element in
            guard RuleHelpers.isInteractive(element),
                  element.isVisible,
                  element.isAccessibilityElement,
                  RuleHelpers.bestAvailableLabel(for: element) == nil else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "interactive_missing_label",
                severity: .high,
                category: .discoverability,
                element: element,
                message: "Interactive accessibility element is missing a readable label.",
                suggestion: "Add an accessibilityLabel or visible title that describes the control."
            )
        }
    }

    static let visibleContentNotExposed = StaticAccessibilityRule(
        ruleId: "visible_content_not_exposed"
    ) { screen in
        screen.elements.compactMap { element in
            guard element.isVisible,
                  !element.isAccessibilityElement,
                  (element.hasVisibleText || element.hasImage),
                  element.childAccessibilityElementCount == 0 else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "visible_content_not_exposed",
                severity: .medium,
                category: .discoverability,
                element: element,
                message: "Visible content is not exposed to accessibility.",
                suggestion: "Expose the element or an accessible child with a useful label."
            )
        }
    }

    static let all: [any AccessibilityRule] = [
        interactiveMissingAccessibilityElement,
        interactiveMissingLabel,
        visibleContentNotExposed,
    ]
}
