import UIKit

final class BrokenButtonsViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Broken Buttons"
        view.backgroundColor = .systemBackground

        let infoLabel = UILabel()
        infoLabel.text = "Intentional issues: icon-only button, tiny tap target, duplicate labels."
        infoLabel.numberOfLines = 0

        let iconButton = UIButton(type: .system)
        iconButton.setImage(UIImage(systemName: "star.fill"), for: .normal)
        iconButton.tintColor = .systemYellow
        iconButton.accessibilityLabel = nil
        iconButton.accessibilityIdentifier = "brokenButtons.iconOnly"

        let tinyButton = UIButton(type: .system)
        tinyButton.setTitle("Go", for: .normal)
        tinyButton.accessibilityIdentifier = "brokenButtons.tiny"
        tinyButton.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            tinyButton.widthAnchor.constraint(equalToConstant: 28),
            tinyButton.heightAnchor.constraint(equalToConstant: 28)
        ])

        let firstEditButton = UIButton(type: .system)
        firstEditButton.setTitle("Edit", for: .normal)
        firstEditButton.accessibilityIdentifier = "brokenButtons.editOne"

        let secondEditButton = UIButton(type: .system)
        secondEditButton.setTitle("Edit", for: .normal)
        secondEditButton.accessibilityIdentifier = "brokenButtons.editTwo"

        let stack = UIStackView(arrangedSubviews: [
            infoLabel,
            iconButton,
            tinyButton,
            firstEditButton,
            secondEditButton,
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
