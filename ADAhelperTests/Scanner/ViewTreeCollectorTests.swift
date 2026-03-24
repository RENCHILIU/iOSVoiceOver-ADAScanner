import XCTest
@testable import ADAhelper

final class ViewTreeCollectorTests: XCTestCase {
    func testCollectorCapturesInteractiveElementAccessibilityFields() {
        let root = TestViewFactory.makeViewTreeWithIconButton()
        let collector = ViewTreeCollector()

        let screen = collector.collect(from: root, screenName: "Fixture")

        XCTAssertEqual(screen.elements.count, 2)
        XCTAssertEqual(screen.elements.last?.accessibilityLabel, nil)
        XCTAssertEqual(screen.elements.last?.isAccessibilityElement, true)
    }
}
