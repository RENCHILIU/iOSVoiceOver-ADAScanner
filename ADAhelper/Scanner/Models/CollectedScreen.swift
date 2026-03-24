import Foundation

struct CollectedScreen: Codable, Equatable {
    let screenName: String
    let capturedAt: Date
    let elements: [CollectedElement]

    init(screenName: String, capturedAt: Date = Date(), elements: [CollectedElement]) {
        self.screenName = screenName
        self.capturedAt = capturedAt
        self.elements = elements
    }
}
