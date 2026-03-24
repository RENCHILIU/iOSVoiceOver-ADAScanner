import UIKit

final class RootNavigationController: UINavigationController, UINavigationControllerDelegate {
    private let scanFlowCoordinator = ScanFlowCoordinator()

    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self

        if let topViewController {
            installToolkitButton(on: topViewController)
        }
    }

    func navigationController(
        _ navigationController: UINavigationController,
        willShow viewController: UIViewController,
        animated: Bool
    ) {
        installToolkitButton(on: viewController)
    }

    private func installToolkitButton(on viewController: UIViewController) {
        #if DEBUG
        viewController.navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "ADA Toolkit",
            style: .plain,
            target: self,
            action: #selector(openToolkit)
        )
        #endif
    }

    @objc private func openToolkit() {
        guard let sourceViewController = topViewController else { return }
        scanFlowCoordinator.presentToolkit(from: sourceViewController)
    }
}
