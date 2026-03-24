import UIKit
import WebKit

final class ReportPreviewViewController: UIViewController {
    private let reportBundle: ScanReportBundle
    private let webView = WKWebView(frame: .zero)

    init(reportBundle: ScanReportBundle) {
        self.reportBundle = reportBundle
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Report Preview"
        view.backgroundColor = .systemBackground

        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        webView.loadFileURL(reportBundle.htmlURL, allowingReadAccessTo: reportBundle.directoryURL)
    }
}
