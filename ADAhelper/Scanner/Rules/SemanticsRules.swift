import UIKit

enum SemanticsRules {
    static let conflictingTraits = StaticAccessibilityRule(ruleId: "conflicting_traits") { screen in
        screen.elements.compactMap { element in
            guard element.isAccessibilityElement,
                  RuleHelpers.hasTrait(element, .button),
                  RuleHelpers.hasTrait(element, .staticText) else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "conflicting_traits",
                severity: .medium,
                category: .semantics,
                element: element,
                message: "Accessibility traits describe conflicting semantics.",
                suggestion: "Keep only the traits that match the control's actual role."
            )
        }
    }

    static let parentChildAccessibilityConflict = StaticAccessibilityRule(
        ruleId: "parent_child_accessibility_conflict"
    ) { screen in
        screen.elements.compactMap { element in
            guard element.isAccessibilityElement,
                  element.childAccessibilityElementCount > 0 else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "parent_child_accessibility_conflict",
                severity: .medium,
                category: .semantics,
                element: element,
                message: "Parent and child elements are both exposed to accessibility.",
                suggestion: "Expose either the parent or the meaningful children, but not both."
            )
        }
    }

    static let duplicateSiblingLabels = StaticAccessibilityRule(
        ruleId: "duplicate_sibling_labels"
    ) { screen in
        let grouped = Dictionary(grouping: screen.elements) { element -> String? in
            guard element.isAccessibilityElement,
                  RuleHelpers.isInteractive(element),
                  let label = RuleHelpers.bestAvailableLabel(for: element) else {
                return nil
            }

            return "\(element.parentPath ?? "root")::\(label.lowercased())"
        }

        return grouped.values.flatMap { elements -> [Issue] in
            guard elements.count > 1 else {
                return []
            }

            return elements.map { element in
                RuleHelpers.makeIssue(
                    ruleId: "duplicate_sibling_labels",
                    severity: .medium,
                    category: .semantics,
                    element: element,
                    message: "Sibling controls share the same accessible label.",
                    suggestion: "Differentiate the labels so VoiceOver users can tell controls apart."
                )
            }
        }
    }

    static let all: [any AccessibilityRule] = [
        conflictingTraits,
        parentChildAccessibilityConflict,
        duplicateSiblingLabels,
    ]
}
