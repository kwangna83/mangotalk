import XCTest

final class MangoTalkLaunchTests: XCTestCase {
    func testNativeFoundationLaunches() {
        let app = XCUIApplication()
        app.launch()

        XCTAssertTrue(app.staticTexts["native-foundation-title"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["configuration-required"].exists)
    }
}
