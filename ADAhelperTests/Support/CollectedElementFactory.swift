import CoreGraphics
import UIKit
@testable import ADAhelper

enum CollectedElementFactory {
    static func button(
        label: String?,
        isAccessibilityElement: Bool = true,
        parentPath: String? = "UIView[0]",
        frame: CGRect = CGRect(x: 0, y: 0, width: 44, height: 44),
        accessibilityTraitsRawValue: UInt64 = UIAccessibilityTraits.button.rawValue
    ) -> CollectedElement {
        makeElement(
            className: "UIButton",
            accessibilityLabel: label,
            displayedText: label,
            accessibilityTraitsRawValue: accessibilityTraitsRawValue,
            frameInScreen: frame,
            isAccessibilityElement: isAccessibilityElement,
            isInteractive: true,
            parentPath: parentPath
        )
    }

    static func siblingButtons(labels: [String]) -> [CollectedElement] {
        labels.enumerated().map { index, label in
            makeElement(
                elementId: "UIButton[0.\(index)]",
                path: "UIButton[0.\(index)]",
                className: "UIButton",
                accessibilityLabel: label,
                displayedText: label,
                accessibilityTraitsRawValue: UIAccessibilityTraits.button.rawValue,
                isAccessibilityElement: true,
                isInteractive: true,
                parentPath: "UIView[0]"
            )
        }
    }

    static func label(
        text: String,
        isAccessibilityElement: Bool = false,
        parentPath: String? = "UIView[0]",
        frame: CGRect = CGRect(x: 0, y: 0, width: 120, height: 20),
        adjustsFontForContentSizeCategory: Bool = false,
        textClipped: Bool = false
    ) -> CollectedElement {
        makeElement(
            className: "UILabel",
            accessibilityLabel: nil,
            displayedText: text,
            frameInScreen: frame,
            isAccessibilityElement: isAccessibilityElement,
            isInteractive: false,
            hasVisibleText: true,
            parentPath: parentPath,
            adjustsFontForContentSizeCategory: adjustsFontForContentSizeCategory,
            textClipped: textClipped
        )
    }

    static func textField(
        label: String?,
        placeholder: String?,
        value: String? = nil,
        parentPath: String? = "UIView[0]",
        frame: CGRect = CGRect(x: 0, y: 0, width: 200, height: 44)
    ) -> CollectedElement {
        makeElement(
            className: "UITextField",
            accessibilityLabel: label,
            accessibilityValue: value,
            displayedText: value,
            placeholderText: placeholder,
            accessibilityTraitsRawValue: UIAccessibilityTraits.none.rawValue,
            frameInScreen: frame,
            isAccessibilityElement: true,
            isInteractive: true,
            parentPath: parentPath
        )
    }

    static func switchControl(
        label: String?,
        value: String?,
        parentPath: String? = "UIView[0]"
    ) -> CollectedElement {
        makeElement(
            className: "UISwitch",
            accessibilityLabel: label,
            accessibilityValue: value,
            accessibilityTraitsRawValue: UIAccessibilityTraits.button.rawValue,
            frameInScreen: CGRect(x: 0, y: 0, width: 51, height: 31),
            isAccessibilityElement: true,
            isInteractive: true,
            parentPath: parentPath
        )
    }

    static func makeElement(
        elementId: String = UUID().uuidString,
        path: String? = nil,
        className: String = "UIView",
        accessibilityIdentifier: String? = nil,
        accessibilityLabel: String? = nil,
        accessibilityHint: String? = nil,
        accessibilityValue: String? = nil,
        displayedText: String? = nil,
        placeholderText: String? = nil,
        accessibilityTraitsRawValue: UInt64 = 0,
        frameInScreen: CGRect = CGRect(x: 0, y: 0, width: 100, height: 44),
        isAccessibilityElement: Bool = false,
        isVisible: Bool = true,
        isInteractive: Bool = false,
        isEnabled: Bool = true,
        hasVisibleText: Bool? = nil,
        hasImage: Bool = false,
        childAccessibilityElementCount: Int = 0,
        numberOfLines: Int? = nil,
        parentPath: String? = nil,
        adjustsFontForContentSizeCategory: Bool = false,
        textClipped: Bool = false,
        foregroundColorHex: String? = nil,
        backgroundColorHex: String? = nil,
        depth: Int = 0
    ) -> CollectedElement {
        let resolvedPath = path ?? elementId
        return CollectedElement(
            elementId: elementId,
            path: resolvedPath,
            parentPath: parentPath,
            className: className,
            accessibilityIdentifier: accessibilityIdentifier,
            accessibilityLabel: accessibilityLabel,
            accessibilityHint: accessibilityHint,
            accessibilityValue: accessibilityValue,
            displayedText: displayedText,
            placeholderText: placeholderText,
            accessibilityTraitsRawValue: accessibilityTraitsRawValue,
            frameInScreen: frameInScreen,
            isAccessibilityElement: isAccessibilityElement,
            isVisible: isVisible,
            isInteractive: isInteractive,
            isEnabled: isEnabled,
            hasVisibleText: hasVisibleText ?? !(displayedText?.isEmpty ?? true),
            hasImage: hasImage,
            childAccessibilityElementCount: childAccessibilityElementCount,
            numberOfLines: numberOfLines,
            adjustsFontForContentSizeCategory: adjustsFontForContentSizeCategory,
            textClipped: textClipped,
            foregroundColorHex: foregroundColorHex,
            backgroundColorHex: backgroundColorHex,
            depth: depth
        )
    }
}
