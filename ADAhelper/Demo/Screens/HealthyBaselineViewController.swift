import UIKit

final class HealthyBaselineViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Healthy Baseline"
        view.backgroundColor = .systemBackground

        let titleLabel = UILabel()
        titleLabel.text = "Mostly healthy screen"
        titleLabel.font = UIFont.preferredFont(forTextStyle: .title2)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.accessibilityIdentifier = "healthy.title"

        let descriptionLabel = UILabel()
        descriptionLabel.text = "This screen should stay comparatively clean when the scanner is implemented."
        descriptionLabel.numberOfLines = 0
        descriptionLabel.font = UIFont.preferredFont(forTextStyle: .body)
        descriptionLabel.adjustsFontForContentSizeCategory = true
        descriptionLabel.accessibilityIdentifier = "healthy.description"

        let saveButton = UIButton(type: .system)
        saveButton.setTitle("Save profile", for: .normal)
        saveButton.accessibilityIdentifier = "healthy.save"

        let notificationsSwitch = UISwitch()
        notificationsSwitch.isOn = true
        notificationsSwitch.accessibilityLabel = "Notifications"
        notificationsSwitch.accessibilityIdentifier = "healthy.notifications"

        let switchRow = UIStackView(arrangedSubviews: [UILabel(), notificationsSwitch])
        switchRow.axis = .horizontal
        switchRow.spacing = 16
        if let label = switchRow.arrangedSubviews.first as? UILabel {
            label.text = "Notifications"
            label.font = UIFont.preferredFont(forTextStyle: .body)
            label.adjustsFontForContentSizeCategory = true
        }

        let stack = UIStackView(arrangedSubviews: [
            titleLabel,
            descriptionLabel,
            saveButton,
            switchRow,
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor, constant: -20),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
        ])
    }
}
