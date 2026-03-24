import Foundation
@testable import ADAhelper

extension ScanSession {
    static func fixture(issueCount: Int = 2) -> ScanSession {
        let screen = CollectedScreen(
            screenName: "Broken Buttons",
            capturedAt: Date(timeIntervalSince1970: 1_711_298_800),
            elements: [
                CollectedElementFactory.button(label: nil),
                CollectedElementFactory.button(label: "Edit"),
            ]
        )

        let baseIssues = [
            Issue(
                id: "interactive_missing_label:UIButton[0.0]",
                ruleId: "interactive_missing_label",
                severity: .high,
                category: .discoverability,
                elementPath: "UIButton[0.0]",
                elementIdentifier: "brokenButtons.iconOnly",
                message: "Interactive accessibility element is missing a readable label.",
                suggestion: "Add an accessibilityLabel or visible title that describes the control."
            ),
            Issue(
                id: "tap_target_too_small:UIButton[0.1]",
                ruleId: "tap_target_too_small",
                severity: .medium,
                category: .interaction,
                elementPath: "UIButton[0.1]",
                elementIdentifier: "brokenButtons.tiny",
                message: "Interactive element has a tap target smaller than 44pt.",
                suggestion: "Increase the control size or add padding so the hit area reaches 44x44pt."
            ),
            Issue(
                id: "duplicate_sibling_labels:UIButton[0.2]",
                ruleId: "duplicate_sibling_labels",
                severity: .low,
                category: .semantics,
                elementPath: "UIButton[0.2]",
                elementIdentifier: "brokenButtons.editOne",
                message: "Sibling controls share the same accessible label.",
                suggestion: "Differentiate the labels so VoiceOver users can tell controls apart."
            ),
        ]

        return ScanSession(
            id: "fixture-session",
            createdAt: Date(timeIntervalSince1970: 1_711_298_860),
            screen: screen,
            issues: Array(baseIssues.prefix(issueCount))
        )
    }
}
