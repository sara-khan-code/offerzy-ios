import XCTest

/// The SDK in the sample app, against a wall on this Mac. Set, for xcodebuild, TEST_RUNNER_OFFERZY_WALL
/// (http://127.0.0.1:5176), TEST_RUNNER_OFFERZY_KEY (a live placement's public key) and
/// TEST_RUNNER_OFFERZY_OFFER (an offer's name that shows on iPhones).
final class OfferzySampleUITests: XCTestCase {
    private let env = ProcessInfo.processInfo.environment

    override func setUp() {
        continueAfterFailure = false
    }

    private func launch(key: String? = nil, user: String = "ios-test-1") -> XCUIApplication {
        let app = XCUIApplication()
        app.launchEnvironment = [
            "OFFERZY_WALL": env["OFFERZY_WALL"] ?? "http://127.0.0.1:5176",
            "OFFERZY_KEY": key ?? env["OFFERZY_KEY"] ?? "",
            "OFFERZY_USER": user,
        ]
        app.launch()
        return app
    }

    /// The sample's line of events. It can only be read with the wall closed: the wall covers it.
    private func waitForEvents(_ app: XCUIApplication, _ expected: String, timeout: TimeInterval = 10) {
        let label = app.staticTexts["events"]
        let done = XCTNSPredicateExpectation(predicate: NSPredicate(format: "label == %@", expected), object: label)
        _ = XCTWaiter().wait(for: [done], timeout: timeout)
        // Says what it was, when it wasn't.
        XCTAssertEqual(label.label, expected)
    }

    private func wallLoaded(_ app: XCUIApplication) -> Bool {
        app.webViews.staticTexts["All offers"].waitForExistence(timeout: 25)
    }

    func testOpensLoadsAndClosesFromTheWall() {
        let app = launch()
        app.buttons["show"].tap()
        XCTAssertTrue(wallLoaded(app), "the wall's offers")
        attach(app, "wall")
        app.webViews.buttons["Close the offerwall"].tap()
        waitForEvents(app, "opened, closed")
    }

    func testTheAppCanCloseIt() {
        let app = launch()
        app.buttons["showThenClose"].tap()
        XCTAssertTrue(wallLoaded(app))
        waitForEvents(app, "opened, closed", timeout: 15)
        XCTAssertTrue(app.buttons["show"].isHittable)
    }

    func testAnOfferOpensInSafariAndTheWallIsStillThereAfter() throws {
        let offer = try XCTUnwrap(env["OFFERZY_OFFER"], "TEST_RUNNER_OFFERZY_OFFER")
        let app = launch()
        app.buttons["show"].tap()
        XCTAssertTrue(wallLoaded(app))
        let card = app.webViews.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", offer)).firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: 5), offer)
        card.tap()
        let start = app.webViews.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Start earning'")).firstMatch
        XCTAssertTrue(start.waitForExistence(timeout: 10), "the offer's Start button")
        start.tap()
        // Safari over the wall, at the offer's link (example.com while testing).
        let address = app.buttons.matching(NSPredicate(format: "identifier == 'URL' AND value CONTAINS 'example.com'")).firstMatch
        XCTAssertTrue(address.waitForExistence(timeout: 15), "Safari over the wall")
        attach(app, "safari")
        XCTAssertTrue(app.webViews.buttons["Close the offerwall"].exists == false, "the wall is under Safari")
        // Safari's own X (the wall's are labelled Close too, but have no identifier), once it has slid in.
        let safariClose = app.buttons.matching(identifier: "Close").firstMatch
        let ready = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isHittable == true"), object: safariClose)
        XCTAssertEqual(XCTWaiter().wait(for: [ready], timeout: 10), .completed, "Safari's close button")
        // At its place on the screen: Safari's bar is another process's, which a plain tap doesn't always reach.
        safariClose.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(address.waitForNonExistence(timeout: 10), "Safari gone")
        // Back on the wall, its offer still open.
        XCTAssertTrue(start.waitForExistence(timeout: 10), "back on the wall")
        attach(app, "back on the wall")
        app.webViews.buttons["Close"].firstMatch.tap()
        app.webViews.buttons["Close the offerwall"].tap()
        waitForEvents(app, "opened, closed")
    }

    func testAPlaceholderUserIdIsRefused() {
        let app = launch(user: "{USER_ID}")
        app.buttons["show"].tap()
        waitForEvents(app, "error INVALID_USER_ID")
        XCTAssertTrue(app.buttons["show"].isHittable, "nothing opened")
    }

    func testAnUnknownKeyIsSaid() {
        let app = launch(key: "ofzy_live_00000000000000000000000000000000")
        app.buttons["show"].tap()
        // The wall says so itself, and the app hears it.
        XCTAssertTrue(app.webViews.staticTexts["Offerwall not available"].waitForExistence(timeout: 25))
        attach(app, "unknown key")
        app.webViews.buttons["Close the offerwall"].tap()
        waitForEvents(app, "opened, error INVALID_KEY, closed")
    }

    func testSigningOutClosesItAndTheNextShowIsRefused() {
        let app = launch()
        app.buttons["showThenSignOut"].tap()
        XCTAssertTrue(wallLoaded(app))
        waitForEvents(app, "opened, closed", timeout: 15)
        app.buttons["show"].tap()
        waitForEvents(app, "opened, closed, error USER_NOT_SET")
    }

    func testOpeningForAnotherUserClosesTheLastWallFirst() {
        let app = launch()
        app.buttons["showThenSwitchUser"].tap()
        XCTAssertTrue(wallLoaded(app))
        // The first one is gone by now, and the other user's is up.
        Thread.sleep(forTimeInterval: 8)
        XCTAssertTrue(wallLoaded(app), "the other user's wall")
        app.webViews.buttons["Close the offerwall"].tap()
        waitForEvents(app, "opened, closed, opened, closed")
    }

    private func attach(_ app: XCUIApplication, _ name: String) {
        let shot = XCTAttachment(screenshot: app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
    }
}
