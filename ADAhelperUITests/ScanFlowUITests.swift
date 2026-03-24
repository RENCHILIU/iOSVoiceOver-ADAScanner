import XCTest

final class ScanFlowUITests: XCTestCase {
    func testToolkitButtonOpensScannerHome() {
        let app = XCUIApplication()
        app.launch()

        app.buttons["ADA Toolkit"].tap()

        XCTAssertTrue(app.navigationBars["ADA Toolkit"].waitForExistence(timeout: 2))
    }
}
