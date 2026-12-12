@testable import Offerzy
import XCTest

/// The same table as the Android SDK's UrlRouterTest.
final class URLRouterTests: XCTestCase {
    private func check(_ route: Route, _ urls: String..., file: StaticString = #filePath, line: UInt = #line) {
        for url in urls { XCTAssertEqual(URLRouter.route(url, wall: "https://offerwall.offerzy.io"), route, url, file: file, line: line) }
    }

    func testTheWallStays() {
        check(
            .stay,
            "https://offerwall.offerzy.io",
            "https://offerwall.offerzy.io/ofzy_live_1?user_id=2",
            "https://offerwall.offerzy.io?x",
            "HTTPS://OFFERWALL.offerzy.io/a"
        )
    }

    func testOtherSitesGoToSafari() {
        check(
            .browser,
            "https://track.offerzy.io/click?offer_id=1",
            "https://t.me/offerzyio",
            "https://apps.apple.com/app/id1",
            // Not the wall, however much they look like it.
            "https://offerwall.offerzy.io.evil.com/",
            "https://offerwall.offerzy.io@evil.com/",
            "https://evil.com\\@offerwall.offerzy.io/",
            "https://offerwall.offerzy.io:8443/",
            "https://evil.com/https://offerwall.offerzy.io/",
            "https://evil.com#https://offerwall.offerzy.io/"
        )
    }

    func testMailAndPhoneGoToTheirApps() {
        check(.system, "mailto:support@offerzy.io", "tel:+1555", "MAILTO:a@b.c")
    }

    func testNothingElseGoesAnywhere() {
        check(
            .drop,
            "http://offerwall.offerzy.io/",
            "http://example.com/",
            "itms-apps://apps.apple.com/app/id1",
            "javascript:alert(1)",
            "file:///etc/hosts",
            "data:text/html,hi",
            "about:blank",
            "https://",
            "nothing"
        )
    }

    func testALocalWallWithAPort() {
        XCTAssertEqual(URLRouter.route("http://127.0.0.1:5176/k?user_id=1", wall: "http://127.0.0.1:5176"), .stay)
        XCTAssertEqual(URLRouter.route("http://127.0.0.1:5177/k", wall: "http://127.0.0.1:5176"), .drop)
    }
}
