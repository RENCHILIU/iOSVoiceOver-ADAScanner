import UIKit

enum DemoScreen: CaseIterable {
    case healthyBaseline

    var title: String {
        switch self {
        case .healthyBaseline:
            return "Healthy Baseline"
        }
    }

    func makeViewController() -> UIViewController {
        let viewController = UIViewController()
        viewController.view.backgroundColor = .systemBackground
        viewController.title = title
        return viewController
    }
}
