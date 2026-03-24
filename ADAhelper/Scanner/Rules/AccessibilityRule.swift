import Foundation

protocol AccessibilityRule {
    var ruleId: String { get }
    func evaluate(screen: CollectedScreen) -> [Issue]
}

extension AccessibilityRule {
    func evaluate(elements: [CollectedElement], screenName: String = "Fixture") -> [Issue] {
        evaluate(screen: CollectedScreen(screenName: screenName, capturedAt: Date(timeIntervalSince1970: 0), elements: elements))
    }
}

struct StaticAccessibilityRule: AccessibilityRule {
    let ruleId: String
    private let evaluator: (CollectedScreen) -> [Issue]

    init(ruleId: String, evaluator: @escaping (CollectedScreen) -> [Issue]) {
        self.ruleId = ruleId
        self.evaluator = evaluator
    }

    func evaluate(screen: CollectedScreen) -> [Issue] {
        evaluator(screen)
    }
}
