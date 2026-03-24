import UIKit

enum DemoScreen: CaseIterable {
    case brokenButtons
    case brokenForm
    case dynamicTypeStress
    case healthyBaseline

    var title: String {
        switch self {
        case .brokenButtons:
            return "Broken Buttons"
        case .brokenForm:
            return "Broken Form"
        case .dynamicTypeStress:
            return "Dynamic Type Stress"
        case .healthyBaseline:
            return "Healthy Baseline"
        }
    }

    func makeViewController() -> UIViewController {
        switch self {
        case .brokenButtons:
            return BrokenButtonsViewController()
        case .brokenForm:
            return BrokenFormViewController()
        case .dynamicTypeStress:
            return DynamicTypeStressViewController()
        case .healthyBaseline:
            return HealthyBaselineViewController()
        }
    }
}
