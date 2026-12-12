@testable import Offerzy
import XCTest

final class WallURLTests: XCTestCase {
    private let v = Offerzy.version

    func testTheLinkCarriesTheKeyTheUserAndTheSdk() {
        XCTAssertEqual(
            WallURL.make(key: "ofzy_live_1", userId: "user_123", options: ShowOptions()),
            "https://offerwall.offerzy.io/ofzy_live_1?user_id=user_123&sdk=ios&sdkv=\(v)"
        )
    }

    func testAndWhatShowWasGiven() {
        XCTAssertEqual(
            WallURL.make(key: "k", userId: "1", options: ShowOptions(offerId: "ofzy_offer_0123456789abcdef", sub1: "a", sub2: "", sub5: "e")),
            "https://offerwall.offerzy.io/k?user_id=1&sdk=ios&sdkv=\(v)&offer=ofzy_offer_0123456789abcdef&sub1=a&sub5=e"
        )
    }

    /// Encoded exactly as the Android SDK encodes it.
    func testAnIdCanHoldAnything() {
        XCTAssertEqual(
            WallURL.make(key: "k", userId: "a b&sdk=ios#/+é", options: ShowOptions()),
            "https://offerwall.offerzy.io/k?user_id=a%20b%26sdk%3Dios%23%2F%2B%C3%A9&sdk=ios&sdkv=\(v)"
        )
    }

    func testUserIds() {
        for id in ["1", "user@example.com", String(repeating: "x", count: 100), "MY_USER_ID", "user_id_42", "nullable", "Nil Armstrong"] {
            XCTAssertTrue(WallURL.isUserId(id), id)
        }
        for id in [
            "", String(repeating: "x", count: 101), "USER_ID", "{USER_ID}", "{user_id}", "[USER_ID]", "USERID", "{{USER_ID}}", "%USER_ID%",
            "<user-id>", "$USER_ID", "null", "NULL", "undefined", "nil", "NaN", "[object Object]", "(null)", "<null>",
        ] {
            XCTAssertFalse(WallURL.isUserId(id), id)
        }
    }

    func testKeys() {
        for key in ["ofzy_live_0123456789abcdef0123456789abcdef", "an-older-key"] { XCTAssertTrue(WallURL.isKey(key), key) }
        for key in [
            "", "two words", "https://offerwall.offerzy.io/ofzy_live_1", "k?user_id=2",
            "ofzy_sk_example", "OFZY_API_example", "ofzy_pb_example",
            "YOUR_PUBLIC_KEY", "your_android_public_key", "YOUR_IOS_PUBLIC_KEY", "YOUR_PRIVATE_KEY",
        ] { XCTAssertFalse(WallURL.isKey(key), key) }
    }

    func testErrorsBridgeToNSError() {
        let error = (OfferzyError(code: .loadFailed, message: "No.") as Error) as NSError
        XCTAssertEqual(error.domain, "io.offerzy.sdk")
        XCTAssertEqual(error.userInfo["code"] as? String, "LOAD_FAILED")
        XCTAssertEqual(error.userInfo["retryable"] as? Bool, true)
        XCTAssertFalse(OfferzyError(code: .invalidKey, message: "").isRetryable)
    }
}
