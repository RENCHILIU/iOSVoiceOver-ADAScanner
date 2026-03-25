import Foundation

enum ColorContrastRules {
    static let insufficientTextContrast = StaticAccessibilityRule(
        ruleId: "insufficient_text_contrast"
    ) { screen in
        screen.elements.compactMap { element in
            guard element.isAccessibilityElement,
                  element.isVisible,
                  element.hasVisibleText,
                  let fg = element.foregroundColorHex,
                  let bg = element.backgroundColorHex else {
                return nil
            }

            let ratio = contrastRatio(hex1: fg, hex2: bg)
            let isLargeText = element.frameInScreen.height >= 36
            let threshold: Double = isLargeText ? 3.0 : 4.5

            guard ratio < threshold else { return nil }

            return RuleHelpers.makeIssue(
                ruleId: "insufficient_text_contrast",
                severity: .high,
                category: .colorContrast,
                element: element,
                message: "Text contrast ratio \(String(format: "%.1f", ratio)):1 is below the \(String(format: "%.1f", threshold)):1 WCAG minimum.",
                suggestion: "Increase contrast between text color (\(fg)) and background (\(bg))."
            )
        }
    }

    static let missingColorInfo = StaticAccessibilityRule(
        ruleId: "color_info_unavailable"
    ) { screen in
        screen.elements.compactMap { element in
            guard element.isAccessibilityElement,
                  element.isVisible,
                  element.hasVisibleText,
                  element.foregroundColorHex == nil || element.backgroundColorHex == nil else {
                return nil
            }

            return RuleHelpers.makeIssue(
                ruleId: "color_info_unavailable",
                severity: .low,
                category: .colorContrast,
                element: element,
                message: "Could not determine text contrast — foreground or background color unavailable.",
                suggestion: "Verify contrast manually or set explicit foreground and background colors."
            )
        }
    }

    static let all: [any AccessibilityRule] = [
        insufficientTextContrast,
        missingColorInfo,
    ]

    // MARK: - Contrast Helpers

    private static func contrastRatio(hex1: String, hex2: String) -> Double {
        let l1 = relativeLuminance(hex: hex1)
        let l2 = relativeLuminance(hex: hex2)
        let lighter = max(l1, l2)
        let darker = min(l1, l2)
        return (lighter + 0.05) / (darker + 0.05)
    }

    private static func relativeLuminance(hex: String) -> Double {
        let rgb = parseHex(hex)
        func linearize(_ c: Double) -> Double {
            c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linearize(rgb.r) + 0.7152 * linearize(rgb.g) + 0.0722 * linearize(rgb.b)
    }

    private static func parseHex(_ hex: String) -> (r: Double, g: Double, b: Double) {
        let clean = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        guard clean.count == 6 else { return (0, 0, 0) }
        let scanner = Scanner(string: clean)
        var value: UInt64 = 0
        scanner.scanHexInt64(&value)
        return (
            r: Double((value >> 16) & 0xFF) / 255.0,
            g: Double((value >> 8) & 0xFF) / 255.0,
            b: Double(value & 0xFF) / 255.0
        )
    }
}
