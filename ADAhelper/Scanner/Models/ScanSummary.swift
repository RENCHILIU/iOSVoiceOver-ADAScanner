import Foundation

struct ScanSummary: Codable, Equatable {
    let totalIssues: Int
    let highCount: Int
    let mediumCount: Int
    let lowCount: Int

    init(issues: [Issue]) {
        totalIssues = issues.count
        highCount = issues.filter { $0.severity == .high }.count
        mediumCount = issues.filter { $0.severity == .medium }.count
        lowCount = issues.filter { $0.severity == .low }.count
    }
}
