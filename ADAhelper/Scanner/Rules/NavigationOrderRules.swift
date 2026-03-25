import Foundation

enum NavigationOrderRules {
    static let unexpectedReadingOrder = StaticAccessibilityRule(
        ruleId: "unexpected_reading_order"
    ) { screen in
        let accessibleElements = screen.elements.filter { $0.isAccessibilityElement && $0.isVisible }
        let grouped = Dictionary(grouping: accessibleElements) { $0.parentPath ?? "" }

        return grouped.values.flatMap { siblings -> [Issue] in
            guard siblings.count > 1 else { return [] }
            var issues: [Issue] = []

            for i in 1..<siblings.count {
                let prev = siblings[i - 1]
                let curr = siblings[i]
                let prevMidY = prev.frameInScreen.midY
                let currMidY = curr.frameInScreen.midY

                if currMidY < prevMidY - 20 {
                    issues.append(RuleHelpers.makeIssue(
                        ruleId: "unexpected_reading_order",
                        severity: .medium,
                        category: .navigationOrder,
                        element: curr,
                        message: "Element appears above its predecessor in the accessibility order, which may confuse VoiceOver navigation.",
                        suggestion: "Reorder views in the hierarchy or set accessibilityElements to define a logical reading order."
                    ))
                }
            }
            return issues
        }
    }

    static let accessibleElementOffscreen = StaticAccessibilityRule(
        ruleId: "accessible_element_offscreen"
    ) { screen in
        screen.elements.compactMap { element in
            guard element.isAccessibilityElement,
                  element.isVisible else {
                return nil
            }

            let frame = element.frameInScreen
            let isOffscreen = frame.maxX < 0 || frame.maxY < 0 || frame.minX > 1200 || frame.minY > 2800

            guard isOffscreen else { return nil }

            return RuleHelpers.makeIssue(
                ruleId: "accessible_element_offscreen",
                severity: .medium,
                category: .navigationOrder,
                element: element,
                message: "Accessible element is positioned entirely offscreen and may trap or confuse VoiceOver focus.",
                suggestion: "Remove the element from the accessibility tree or move it onscreen."
            )
        }
    }

    static let all: [any AccessibilityRule] = [
        unexpectedReadingOrder,
        accessibleElementOffscreen,
    ]
}
