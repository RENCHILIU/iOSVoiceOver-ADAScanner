import Foundation

enum ContentQualityRules {
    static let emptyOrWhitespaceLabel = StaticAccessibilityRule(ruleId: "empty_or_whitespace_label") { screen in
        screen.elements.compactMap { element in
            guard element.isAccessibilityElement,
                  element.accessibilityLabel != nil,
                  RuleHelpers.normalizedLabel(element.accessibilityLabel) == nil else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "empty_or_whitespace_label",
                severity: .medium,
                category: .contentQuality,
                element: element,
                message: "Accessibility label is empty or whitespace only.",
                suggestion: "Replace the empty label with a concise description of the element."
            )
        }
    }

    static let genericLabel = StaticAccessibilityRule(ruleId: "generic_label") { screen in
        let genericLabels = Set(["button", "image", "icon", "more"])

        return screen.elements.compactMap { element in
            guard let label = RuleHelpers.bestAvailableLabel(for: element)?.lowercased(),
                  genericLabels.contains(label) else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "generic_label",
                severity: .low,
                category: .contentQuality,
                element: element,
                message: "Accessible label is too generic to be helpful.",
                suggestion: "Use a label that describes the specific action or content."
            )
        }
    }

    static let placeholderAsOnlyLabel = StaticAccessibilityRule(ruleId: "placeholder_as_only_label") { screen in
        screen.elements.compactMap { element in
            guard element.className == "UITextField",
                  RuleHelpers.normalizedLabel(element.accessibilityLabel) == nil,
                  RuleHelpers.normalizedLabel(element.placeholderText) != nil else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "placeholder_as_only_label",
                severity: .high,
                category: .contentQuality,
                element: element,
                message: "Text field relies on placeholder text as its only label.",
                suggestion: "Add a dedicated accessibilityLabel or visible field label."
            )
        }
    }

    static let missingStateDescription = StaticAccessibilityRule(ruleId: "missing_state_description") { screen in
        screen.elements.compactMap { element in
            guard element.className == "UISwitch",
                  RuleHelpers.normalizedLabel(element.accessibilityValue) == nil else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "missing_state_description",
                severity: .medium,
                category: .contentQuality,
                element: element,
                message: "Stateful control is missing a readable state description.",
                suggestion: "Expose the current state through accessibilityValue."
            )
        }
    }

    static let all: [any AccessibilityRule] = [
        emptyOrWhitespaceLabel,
        genericLabel,
        placeholderAsOnlyLabel,
        missingStateDescription,
    ]
}
