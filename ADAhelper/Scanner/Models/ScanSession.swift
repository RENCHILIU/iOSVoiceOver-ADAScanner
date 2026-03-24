import Foundation

struct ScanSession: Codable, Equatable {
    let id: String
    let createdAt: Date
    let screen: CollectedScreen
    let issues: [Issue]
    let summary: ScanSummary

    init(
        id: String = UUID().uuidString,
        createdAt: Date = Date(),
        screen: CollectedScreen,
        issues: [Issue]
    ) {
        self.id = id
        self.createdAt = createdAt
        self.screen = screen
        self.issues = issues
        self.summary = ScanSummary(issues: issues)
    }
}
