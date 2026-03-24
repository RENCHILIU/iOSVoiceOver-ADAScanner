import UIKit

final class ScanFlowCoordinator {
    private weak var sourceViewController: UIViewController?

    func presentToolkit(from sourceViewController: UIViewController) {
        self.sourceViewController = sourceViewController

        let toolkit = ADAToolkitHomeViewController(coordinator: self)
        let navigationController = UINavigationController(rootViewController: toolkit)
        sourceViewController.present(navigationController, animated: true)
    }

    func dismissToolkit(from viewController: UIViewController) {
        viewController.dismiss(animated: true)
    }
}
