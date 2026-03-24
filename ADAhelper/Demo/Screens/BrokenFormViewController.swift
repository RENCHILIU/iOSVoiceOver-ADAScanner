import UIKit

final class BrokenFormViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Broken Form"
        view.backgroundColor = .systemBackground

        let infoLabel = UILabel()
        infoLabel.text = "Intentional issues: placeholder-only fields and an unlabeled icon action."
        infoLabel.numberOfLines = 0

        let emailField = UITextField()
        emailField.borderStyle = .roundedRect
        emailField.placeholder = "Email"
        emailField.accessibilityLabel = nil
        emailField.accessibilityIdentifier = "brokenForm.email"

        let passwordField = UITextField()
        passwordField.borderStyle = .roundedRect
        passwordField.placeholder = "Password"
        passwordField.isSecureTextEntry = true
        passwordField.accessibilityLabel = nil
        passwordField.accessibilityIdentifier = "brokenForm.password"

        let trailingButton = UIButton(type: .system)
        trailingButton.setImage(UIImage(systemName: "paperplane.fill"), for: .normal)
        trailingButton.accessibilityLabel = nil
        trailingButton.accessibilityIdentifier = "brokenForm.send"

        let stack = UIStackView(arrangedSubviews: [
            infoLabel,
            emailField,
            passwordField,
            trailingButton,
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
