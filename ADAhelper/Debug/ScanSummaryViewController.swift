import UIKit

final class ScanSummaryViewController: UIViewController {
    private let reportBundle: ScanReportBundle
    private weak var coordinator: ScanFlowCoordinator?
    private let issueListDataSource: IssueListDataSource

    init(reportBundle: ScanReportBundle, coordinator: ScanFlowCoordinator) {
        self.reportBundle = reportBundle
        self.coordinator = coordinator
        self.issueListDataSource = IssueListDataSource(issues: reportBundle.session.issues)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Scan Summary"
        view.backgroundColor = .systemBackground

        let headingLabel = UILabel()
        headingLabel.translatesAutoresizingMaskIntoConstraints = false
        headingLabel.font = .preferredFont(forTextStyle: .title1)
        headingLabel.text = reportBundle.session.issues.isEmpty ? "No Issues Found" : "Issues Found"

        let countLabel = UILabel()
        countLabel.translatesAutoresizingMaskIntoConstraints = false
        countLabel.font = .preferredFont(forTextStyle: .body)
        countLabel.textColor = .secondaryLabel
        countLabel.numberOfLines = 0
        countLabel.text = "\(reportBundle.session.summary.totalIssues) total issues on \(reportBundle.session.screen.screenName)"

        let previewButton = UIButton(type: .system)
        previewButton.translatesAutoresizingMaskIntoConstraints = false
        previewButton.configuration = .bordered()
        previewButton.configuration?.title = "Preview HTML"
        previewButton.addTarget(self, action: #selector(previewTapped), for: .touchUpInside)

        let shareButton = UIButton(type: .system)
        shareButton.translatesAutoresizingMaskIntoConstraints = false
        shareButton.configuration = .borderedProminent()
        shareButton.configuration?.title = "Share Report"
        shareButton.addTarget(self, action: #selector(shareTapped), for: .touchUpInside)

        let buttonStack = UIStackView(arrangedSubviews: [previewButton, shareButton])
        buttonStack.translatesAutoresizingMaskIntoConstraints = false
        buttonStack.axis = .horizontal
        buttonStack.spacing = 12
        buttonStack.distribution = .fillEqually

        let tableView = UITableView(frame: .zero, style: .insetGrouped)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = issueListDataSource

        view.addSubview(headingLabel)
        view.addSubview(countLabel)
        view.addSubview(buttonStack)
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            headingLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            headingLabel.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            headingLabel.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),

            countLabel.topAnchor.constraint(equalTo: headingLabel.bottomAnchor, constant: 8),
            countLabel.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            countLabel.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),

            buttonStack.topAnchor.constraint(equalTo: countLabel.bottomAnchor, constant: 20),
            buttonStack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            buttonStack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),

            tableView.topAnchor.constraint(equalTo: buttonStack.bottomAnchor, constant: 20),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
    }

    @objc private func previewTapped() {
        coordinator?.presentPreview(for: reportBundle, from: self)
    }

    @objc private func shareTapped() {
        coordinator?.share(reportBundle: reportBundle, from: self)
    }
}
