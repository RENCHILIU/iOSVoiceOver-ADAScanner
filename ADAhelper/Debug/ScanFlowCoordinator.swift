import UIKit

final class ScanFlowCoordinator {
    enum ScanFlowError: LocalizedError {
        case missingSourceViewController

        var errorDescription: String? {
            switch self {
            case .missingSourceViewController:
                return "The original screen is no longer available for scanning."
            }
        }
    }

    private weak var sourceViewController: UIViewController?
    private let scanRunner: ScanRunner

    init(scanRunner: ScanRunner = ScanRunner()) {
        self.scanRunner = scanRunner
    }

    func presentToolkit(from sourceViewController: UIViewController) {
        self.sourceViewController = sourceViewController

        let toolkit = ADAToolkitHomeViewController(coordinator: self)
        let navigationController = UINavigationController(rootViewController: toolkit)
        navigationController.modalPresentationStyle = .fullScreen
        sourceViewController.present(navigationController, animated: true)
    }

    func dismissToolkit(from viewController: UIViewController) {
        viewController.dismiss(animated: true)
    }

    func runScan(from toolkitViewController: UIViewController) {
        do {
            guard let sourceViewController else {
                throw ScanFlowError.missingSourceViewController
            }

            let reportBundle = try scanRunner.run(on: sourceViewController)
            let summaryViewController = ScanSummaryViewController(
                reportBundle: reportBundle,
                coordinator: self
            )
            toolkitViewController.navigationController?.pushViewController(summaryViewController, animated: true)
        } catch {
            presentErrorAlert(message: error.localizedDescription, from: toolkitViewController)
        }
    }

    func presentPreview(for reportBundle: ScanReportBundle, from viewController: UIViewController) {
        let previewViewController = ReportPreviewViewController(reportBundle: reportBundle)
        viewController.navigationController?.pushViewController(previewViewController, animated: true)
    }

    func share(reportBundle: ScanReportBundle, from viewController: UIViewController) {
        let items = [reportBundle.htmlURL, reportBundle.jsonURL, reportBundle.screenshotURL].compactMap { $0 }
        let activityViewController = UIActivityViewController(activityItems: items, applicationActivities: nil)
        viewController.present(activityViewController, animated: true)
    }

    private func presentErrorAlert(message: String, from viewController: UIViewController) {
        let alertController = UIAlertController(title: "Scan Failed", message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        viewController.present(alertController, animated: true)
    }
}
