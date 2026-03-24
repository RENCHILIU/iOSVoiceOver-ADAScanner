import Foundation

struct JSONReportEncoder {
    private let encoder: JSONEncoder

    init() {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        self.encoder = encoder
    }

    func encode(session: ScanSession) throws -> Data {
        try encoder.encode(session)
    }
}
