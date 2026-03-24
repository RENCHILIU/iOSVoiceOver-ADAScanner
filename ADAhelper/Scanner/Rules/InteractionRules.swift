import Foundation

enum InteractionRules {
    static let tapTargetTooSmall = StaticAccessibilityRule(ruleId: "tap_target_too_small") { screen in
        screen.elements.compactMap { element in
            guard RuleHelpers.isInteractive(element),
                  element.isVisible,
                  element.frameInScreen.width < 44 || element.frameInScreen.height < 44 else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "tap_target_too_small",
                severity: .high,
                category: .interaction,
                element: element,
                message: "Interactive element has a tap target smaller than 44pt.",
                suggestion: "Increase the control size or add padding so the hit area reaches 44x44pt."
            )
        }
    }

    static let offscreenOrInvalidFrame = StaticAccessibilityRule(ruleId: "offscreen_or_invalid_frame") { screen in
        screen.elements.compactMap { element in
            guard RuleHelpers.isInteractive(element),
                  element.frameInScreen.width <= 0 || element.frameInScreen.height <= 0 else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "offscreen_or_invalid_frame",
                severity: .medium,
                category: .interaction,
                element: element,
                message: "Interactive element has an invalid frame.",
                suggestion: "Check the layout so the control has a positive size on screen."
            )
        }
    }

    static let coveredOrObscuredInteraction = StaticAccessibilityRule(
        ruleId: "covered_or_obscured_interaction"
    ) { screen in
        screen.elements.compactMap { element in
            guard RuleHelpers.isInteractive(element),
                  !element.isVisible else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "covered_or_obscured_interaction",
                severity: .medium,
                category: .interaction,
                element: element,
                message: "Interactive element is not currently visible on screen.",
                suggestion: "Check whether the control is hidden, clipped, or covered by another view."
            )
        }
    }

    static let all: [any AccessibilityRule] = [
        tapTargetTooSmall,
        offscreenOrInvalidFrame,
        coveredOrObscuredInteraction,
    ]
}
