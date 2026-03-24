import UIKit

enum TestViewFactory {
    static func makeViewTreeWithIconButton() -> UIView {
        let root = UIView(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        root.backgroundColor = .white

        let iconButton = UIButton(type: .system)
        iconButton.frame = CGRect(x: 20, y: 20, width: 44, height: 44)
        iconButton.setImage(UIImage(systemName: "star.fill"), for: .normal)
        iconButton.accessibilityLabel = nil
        iconButton.isAccessibilityElement = true

        root.addSubview(iconButton)
        return root
    }
}
