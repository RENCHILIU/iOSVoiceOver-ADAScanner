import Foundation

struct ReportFileNamer {
    func directoryName(for session: ScanSession) -> String {
        "\(timestamp(for: session.createdAt))-\(sanitize(session.screen.screenName))"
    }

    private func timestamp(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: date)
    }

    private func sanitize(_ value: String) -> String {
        let lowered = value.lowercased()
        let filtered = lowered.map { character -> Character in
            switch character {
            case "a"..."z", "0"..."9":
                return character
            default:
                return "-"
            }
        }

        return String(filtered).replacingOccurrences(of: "-+", with: "-", options: .regularExpression)
    }
}
