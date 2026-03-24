import UIKit

final class ADAToolkitHomeViewController: UIViewController {
    private weak var coordinator: ScanFlowCoordinator?
    private let scanButton = UIButton(type: .system)

    init(coordinator: ScanFlowCoordinator) {
        self.coordinator = coordinator
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "ADA Toolkit"
        view.backgroundColor = .systemBackground
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeTapped)
        )

        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        label.textAlignment = .center
        label.font = .preferredFont(forTextStyle: .title3)
        label.text = "Run accessibility scans and preview reports."

        scanButton.translatesAutoresizingMaskIntoConstraints = false
        scanButton.configuration = .filled()
        scanButton.configuration?.title = "Scan Current Screen"
        scanButton.addTarget(self, action: #selector(scanTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [label, scanButton])
        stack.translatesAutoresizingMaskIntoConstraints = false
        stack.axis = .vertical
        stack.spacing = 20

        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }

    @objc private func closeTapped() {
        coordinator?.dismissToolkit(from: self)
    }

    @objc private func scanTapped() {
        coordinator?.runScan(from: self)
    }
}
