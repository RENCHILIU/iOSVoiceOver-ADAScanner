import UIKit

final class ViewTreeCollector {
    private let visibilityEvaluator: VisibilityEvaluator
    private let pathBuilder: ElementPathBuilder

    init(
        visibilityEvaluator: VisibilityEvaluator = VisibilityEvaluator(),
        pathBuilder: ElementPathBuilder = ElementPathBuilder()
    ) {
        self.visibilityEvaluator = visibilityEvaluator
        self.pathBuilder = pathBuilder
    }

    func collect(from rootView: UIView, screenName: String) -> CollectedScreen {
        rootView.layoutIfNeeded()

        var elements: [CollectedElement] = []
        collectSubviews(
            of: rootView,
            rootView: rootView,
            parentPath: nil,
            indexPath: [0],
            into: &elements
        )

        return CollectedScreen(screenName: screenName, elements: elements)
    }

    private func collectSubviews(
        of view: UIView,
        rootView: UIView,
        parentPath: String?,
        indexPath: [Int],
        into elements: inout [CollectedElement]
    ) {
        let path = pathBuilder.path(for: view, indexPath: indexPath)
        elements.append(makeCollectedElement(for: view, rootView: rootView, parentPath: parentPath, path: path))

        if view.isAccessibilityElement {
            return
        }

        for (index, subview) in view.subviews.enumerated() {
            collectSubviews(
                of: subview,
                rootView: rootView,
                parentPath: path,
                indexPath: indexPath + [index],
                into: &elements
            )
        }
    }

    private func makeCollectedElement(
        for view: UIView,
        rootView: UIView,
        parentPath: String?,
        path: String
    ) -> CollectedElement {
        let frameInScreen = view.convert(view.bounds, to: rootView)
        let displayedText = displayedText(for: view)

        return CollectedElement(
            elementId: path,
            path: path,
            parentPath: parentPath,
            className: String(describing: type(of: view)),
            accessibilityIdentifier: view.accessibilityIdentifier,
            accessibilityLabel: view.accessibilityLabel,
            accessibilityHint: view.accessibilityHint,
            accessibilityValue: accessibilityValue(for: view),
            displayedText: displayedText,
            placeholderText: placeholderText(for: view),
            accessibilityTraitsRawValue: view.accessibilityTraits.rawValue,
            frameInScreen: frameInScreen,
            isAccessibilityElement: view.isAccessibilityElement,
            isVisible: visibilityEvaluator.isVisible(view, within: rootView),
            isInteractive: isInteractive(view),
            isEnabled: isEnabled(view),
            hasVisibleText: !(displayedText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true),
            hasImage: hasImage(view),
            childAccessibilityElementCount: countAccessibleDescendants(in: view),
            numberOfLines: numberOfLines(for: view),
            adjustsFontForContentSizeCategory: adjustsFontForContentSizeCategory(for: view),
            textClipped: textClipped(for: view),
            foregroundColorHex: foregroundColorHex(for: view),
            backgroundColorHex: backgroundColorHex(for: view),
            depth: depthInHierarchy(for: view, rootView: rootView)
        )
    }

    private func displayedText(for view: UIView) -> String? {
        if let label = view as? UILabel {
            return label.text
        }

        if let button = view as? UIButton {
            return button.currentTitle
        }

        if let textField = view as? UITextField {
            return textField.text
        }

        if let textView = view as? UITextView {
            return textView.text
        }

        return nil
    }

    private func placeholderText(for view: UIView) -> String? {
        (view as? UITextField)?.placeholder
    }

    private func accessibilityValue(for view: UIView) -> String? {
        if let toggle = view as? UISwitch {
            return toggle.isOn ? "On" : "Off"
        }

        return view.accessibilityValue
    }

    private func isInteractive(_ view: UIView) -> Bool {
        if let control = view as? UIControl {
            return control.isEnabled
        }

        return !(view.gestureRecognizers?.isEmpty ?? true)
    }

    private func isEnabled(_ view: UIView) -> Bool {
        (view as? UIControl)?.isEnabled ?? true
    }

    private func hasImage(_ view: UIView) -> Bool {
        if let imageView = view as? UIImageView {
            return imageView.image != nil
        }

        if let button = view as? UIButton {
            return button.currentImage != nil
        }

        return false
    }

    private func countAccessibleDescendants(in view: UIView) -> Int {
        view.subviews.reduce(0) { partialResult, subview in
            let current = subview.isAccessibilityElement ? 1 : 0
            return partialResult + current + countAccessibleDescendants(in: subview)
        }
    }

    private func numberOfLines(for view: UIView) -> Int? {
        if let label = view as? UILabel {
            return label.numberOfLines
        }

        return (view as? UIButton)?.titleLabel?.numberOfLines
    }

    private func adjustsFontForContentSizeCategory(for view: UIView) -> Bool {
        if let label = view as? UILabel {
            return label.adjustsFontForContentSizeCategory
        }

        if let textField = view as? UITextField {
            return textField.adjustsFontForContentSizeCategory
        }

        if let textView = view as? UITextView {
            return textView.adjustsFontForContentSizeCategory
        }

        if let button = view as? UIButton {
            return button.titleLabel?.adjustsFontForContentSizeCategory ?? false
        }

        return false
    }

    private func textClipped(for view: UIView) -> Bool {
        guard let textView = textBearingView(for: view),
              let text = textView.text,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }

        let measuredSize = text.boundingRect(
            with: CGSize(width: max(textView.bounds.width, 1), height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: [.font: textView.font],
            context: nil
        ).integral.size

        return measuredSize.height > textView.bounds.height + 1 || measuredSize.width > textView.bounds.width + 1
    }

    private func foregroundColorHex(for view: UIView) -> String? {
        if let label = view as? UILabel {
            return label.textColor.hexString
        }
        if let textField = view as? UITextField {
            return textField.textColor?.hexString
        }
        if let textView = view as? UITextView {
            return textView.textColor?.hexString
        }
        if let button = view as? UIButton {
            return button.titleColor(for: .normal)?.hexString
        }
        return nil
    }

    private func backgroundColorHex(for view: UIView) -> String? {
        view.backgroundColor?.hexString
    }

    private func depthInHierarchy(for view: UIView, rootView: UIView) -> Int {
        var depth = 0
        var current: UIView? = view
        while let parent = current?.superview, current !== rootView {
            depth += 1
            current = parent
        }
        return depth
    }

    private func textBearingView(for view: UIView) -> (text: String?, font: UIFont, bounds: CGRect)? {
        if let label = view as? UILabel, let font = label.font {
            return (label.text, font, label.bounds)
        }

        if let button = view as? UIButton, let label = button.titleLabel, let font = label.font {
            return (button.currentTitle, font, label.bounds)
        }

        if let textField = view as? UITextField, let font = textField.font {
            return (textField.text ?? textField.placeholder, font, textField.bounds)
        }

        if let textView = view as? UITextView, let font = textView.font {
            return (textView.text, font, textView.bounds)
        }

        return nil
    }
}

private extension UIColor {
    var hexString: String {
        var r: CGFloat = 0
        var g: CGFloat = 0
        var b: CGFloat = 0
        getRed(&r, green: &g, blue: &b, alpha: nil)
        return String(format: "#%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255))
    }
}
