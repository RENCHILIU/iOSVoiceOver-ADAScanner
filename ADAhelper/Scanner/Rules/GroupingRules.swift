import Foundation

enum GroupingRules {
    static let tooManyDirectChildren = StaticAccessibilityRule(
        ruleId: "too_many_direct_children"
    ) { screen in
        let parentCounts = Dictionary(grouping: screen.elements.filter { $0.isAccessibilityElement }) { $0.parentPath ?? "" }

        return parentCounts.compactMap { parentPath, children -> Issue? in
            guard children.count > 10,
                  let parent = screen.elements.first(where: { $0.path == parentPath }) else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "too_many_direct_children",
                severity: .medium,
                category: .grouping,
                element: parent,
                message: "Container has \(children.count) direct accessible children, making VoiceOver navigation tedious.",
                suggestion: "Group related elements using accessibilityElements or intermediate container views."
            )
        }
    }

    static let ungroupedLabelTextFieldPair = StaticAccessibilityRule(
        ruleId: "ungrouped_label_textfield_pair"
    ) { screen in
        let grouped = Dictionary(grouping: screen.elements) { $0.parentPath ?? "" }

        return grouped.values.flatMap { siblings -> [Issue] in
            guard siblings.count > 1 else { return [] }
            var issues: [Issue] = []

            for i in 0..<(siblings.count - 1) {
                let first = siblings[i]
                let second = siblings[i + 1]

                let labelElement: CollectedElement?
                let fieldElement: CollectedElement?

                if first.className == "UILabel" && second.className == "UITextField" {
                    labelElement = first
                    fieldElement = second
                } else if first.className == "UITextField" && second.className == "UILabel" {
                    labelElement = second
                    fieldElement = first
                } else {
                    continue
                }

                guard let label = labelElement, let field = fieldElement else { continue }

                let labelText = RuleHelpers.normalizedLabel(label.displayedText)
                let fieldLabel = RuleHelpers.normalizedLabel(field.accessibilityLabel)

                if fieldLabel == nil || (labelText != nil && fieldLabel != labelText) {
                    let proximity = abs(label.frameInScreen.maxY - field.frameInScreen.minY) < 20
                        || abs(label.frameInScreen.maxX - field.frameInScreen.minX) < 20

                    if proximity {
                        issues.append(RuleHelpers.makeIssue(
                            ruleId: "ungrouped_label_textfield_pair",
                            severity: .low,
                            category: .grouping,
                            element: field,
                            message: "Text field appears adjacent to a label but does not incorporate the label text in its accessibility label.",
                            suggestion: "Set the text field's accessibilityLabel to include the adjacent label text, or group them as a single accessible element."
                        ))
                    }
                }
            }
            return issues
        }
    }

    static let all: [any AccessibilityRule] = [
        tooManyDirectChildren,
        ungroupedLabelTextFieldPair,
    ]
}
