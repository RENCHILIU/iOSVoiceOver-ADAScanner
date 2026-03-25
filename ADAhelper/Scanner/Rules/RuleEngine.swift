import Foundation

struct RuleEngine {
    let rules: [any AccessibilityRule]

    func evaluate(screen: CollectedScreen) -> [Issue] {
        rules.flatMap { $0.evaluate(screen: screen) }
    }

    static var v1: RuleEngine {
        RuleEngine(
            rules: DiscoverabilityRules.all
                + SemanticsRules.all
                + InteractionRules.all
                + TextLayoutRules.all
                + ContentQualityRules.all
                + ColorContrastRules.all
                + NavigationOrderRules.all
                + GroupingRules.all
        )
    }
}
