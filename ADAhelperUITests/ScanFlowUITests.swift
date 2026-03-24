import XCTest

final class ScanFlowUITests: XCTestCase {
    func testToolkitButtonOpensScannerHome() {
        let app = XCUIApplication()
        app.launch()

        app.buttons["ADA Toolkit"].tap()

        XCTAssertTrue(app.navigationBars["ADA Toolkit"].waitForExistence(timeout: 2))
    }

    func testScanningBrokenButtonsShowsIssueSummary() {
        let app = XCUIApplication()
        app.launch()

        app.tables.staticTexts["Broken Buttons"].tap()
        app.buttons["ADA Toolkit"].tap()
        app.buttons["Scan Current Screen"].tap()

        XCTAssertTrue(app.staticTexts["Issues Found"].waitForExistence(timeout: 3))
    }
}
