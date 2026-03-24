import XCTest

final class AppLaunchUITests: XCTestCase {
    func testLaunchShowsDemoCatalogTitle() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.navigationBars["Demo Screens"].waitForExistence(timeout: 2))
    }
}
