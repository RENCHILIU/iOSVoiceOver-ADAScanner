import XCTest
@testable import ADAhelper

final class DemoCatalogViewControllerTests: XCTestCase {
    func testCatalogContainsFourFixtureScreens() {
        let controller = DemoCatalogViewController()
        controller.loadViewIfNeeded()

        XCTAssertEqual(controller.tableView(controller.tableView, numberOfRowsInSection: 0), 4)
    }
}
