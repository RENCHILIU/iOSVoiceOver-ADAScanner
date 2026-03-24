import UIKit

final class DynamicTypeStressViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Dynamic Type Stress"
        view.backgroundColor = .systemBackground

        let infoLabel = UILabel()
        infoLabel.text = "Intentional issues: fixed-height text rows that are likely to clip under larger content sizes."
        infoLabel.numberOfLines = 0

        let longTitleLabel = UILabel()
        longTitleLabel.text = "This intentionally long single-line headline is likely to truncate when Dynamic Type grows."
        longTitleLabel.font = UIFont.systemFont(ofSize: 17, weight: .semibold)
        longTitleLabel.numberOfLines = 1
        longTitleLabel.setContentCompressionResistancePriority(.required, for: .vertical)
        longTitleLabel.accessibilityIdentifier = "dynamicTypeStress.headline"

        let subtitleLabel = UILabel()
        subtitleLabel.text = "Another long line of text that uses fixed layout assumptions."
        subtitleLabel.font = UIFont.systemFont(ofSize: 15)
        subtitleLabel.numberOfLines = 1
        subtitleLabel.accessibilityIdentifier = "dynamicTypeStress.subtitle"

        let textContainer = UIStackView(arrangedSubviews: [longTitleLabel, subtitleLabel])
        textContainer.axis = .vertical
        textContainer.spacing = 8
        textContainer.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [infoLabel, textContainer])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            textContainer.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
}
