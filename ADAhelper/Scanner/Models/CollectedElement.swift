import UIKit

struct CollectedElement: Codable, Equatable {
    let elementId: String
    let path: String
    let parentPath: String?
    let className: String
    let accessibilityIdentifier: String?
    let accessibilityLabel: String?
    let accessibilityHint: String?
    let accessibilityValue: String?
    let displayedText: String?
    let placeholderText: String?
    let accessibilityTraitsRawValue: UInt64
    let frameInScreen: CGRect
    let isAccessibilityElement: Bool
    let isVisible: Bool
    let isInteractive: Bool
    let isEnabled: Bool
    let hasVisibleText: Bool
    let hasImage: Bool
    let childAccessibilityElementCount: Int
    let numberOfLines: Int?
    let adjustsFontForContentSizeCategory: Bool
    let textClipped: Bool
    let foregroundColorHex: String?
    let backgroundColorHex: String?
    let depth: Int
}
