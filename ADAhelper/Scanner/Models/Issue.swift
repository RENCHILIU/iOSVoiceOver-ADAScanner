import Foundation

struct Issue: Codable, Equatable, Identifiable {
    enum Severity: String, Codable, CaseIterable {
        case high
        case medium
        case low

        var displayName: String {
            rawValue.capitalized
        }
    }

    enum Category: String, Codable, CaseIterable {
        case discoverability
        case semantics
        case interaction
        case textLayout = "text_layout"
        case contentQuality = "content_quality"

        var displayName: String {
            switch self {
            case .discoverability:
                return "Discoverability"
            case .semantics:
                return "Semantics"
            case .interaction:
                return "Interaction"
            case .textLayout:
                return "Text & Layout"
            case .contentQuality:
                return "Content Quality"
            }
        }
    }

    let id: String
    let ruleId: String
    let severity: Severity
    let category: Category
    let elementPath: String
    let elementIdentifier: String?
    let message: String
    let suggestion: String
}
