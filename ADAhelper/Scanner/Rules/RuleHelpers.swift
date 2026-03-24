import UIKit

enum RuleHelpers {
    static func isInteractive(_ element: CollectedElement) -> Bool {
        element.isInteractive && element.isEnabled
    }

    static func normalizedLabel(_ value: String?) -> String? {
        guard let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines),
              !trimmed.isEmpty else {
            return nil
        }

        return trimmed
    }

    static func bestAvailableLabel(for element: CollectedElement) -> String? {
        normalizedLabel(element.accessibilityLabel)
            ?? normalizedLabel(element.displayedText)
    }

    static func hasTrait(_ element: CollectedElement, _ trait: UIAccessibilityTraits) -> Bool {
        element.accessibilityTraitsRawValue & trait.rawValue != 0
    }

    static func supportsDynamicTypeCheck(for element: CollectedElement) -> Bool {
        switch element.className {
        case "UILabel", "UIButton", "UITextField", "UITextView":
            return true
        default:
            return false
        }
    }

    static func makeIssue(
        ruleId: String,
        severity: Issue.Severity,
        category: Issue.Category,
        element: CollectedElement,
        message: String,
        suggestion: String
    ) -> Issue {
        Issue(
            id: "\(ruleId):\(element.path)",
            ruleId: ruleId,
            severity: severity,
            category: category,
            elementPath: element.path,
            elementIdentifier: element.accessibilityIdentifier,
            message: message,
            suggestion: suggestion
        )
    }
}
