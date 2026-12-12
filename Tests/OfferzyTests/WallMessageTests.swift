@testable import Offerzy
import XCTest

final class WallMessageTests: XCTestCase {
    /// The wall's own file of messages (apps/wall/src/bridge-fixtures.json in the Offerzy repository), copied here.
    func testHearsTheWallsMessagesAsTheWallMeansThem() throws {
        let url = try XCTUnwrap(Bundle.module.url(forResource: "bridge-fixtures", withExtension: "json"))
        let file = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: url)) as? [String: Any])
        let cases = try XCTUnwrap(file["toApp"] as? [[String: Any]])
        XCTAssertGreaterThan(cases.count, 20)
        for item in cases {
            let name = item["name"] as? String ?? "?"
            // Each message as the wall sends it: JSON text, or the text itself when it isn't an object.
            let message: String?
            switch item["message"] {
            case let text as String: message = text
            case is NSNull, nil: message = nil
            case let value?: message = String(data: try JSONSerialization.data(withJSONObject: value, options: .fragmentsAllowed), encoding: .utf8)
            }
            let expected = (item["heard"] as? [String: Any]).map(normalised)
            let heard = WallMessage.parse(message).map(asDictionary).map(normalised)
            XCTAssertEqual(heard as NSDictionary?, expected as NSDictionary?, name)
        }
    }

    func testIgnoresWhatsTooBig() {
        let long = String(repeating: "x", count: 3000)
        XCTAssertNil(WallMessage.parse("{\"offerzy\":1,\"type\":\"close\",\"pad\":\"\(String(repeating: "x", count: 70000))\"}"))
        XCTAssertEqual(WallMessage.parse("{\"offerzy\":1,\"type\":\"open\",\"data\":{\"url\":\"https://\(long)\"}}"), .open(id: nil, url: ""))
        XCTAssertEqual(WallMessage.parse("{\"offerzy\":1,\"type\":\"close\"}"), .close)
        XCTAssertNil(WallMessage.parse(nil))
    }

    func testBooleansAreNotNumbersAndNumbersAreNotBooleans() {
        XCTAssertNil(WallMessage.parse("{\"offerzy\":true,\"type\":\"close\"}"))
        XCTAssertNil(WallMessage.parse("{\"offerzy\":1,\"type\":\"reward\",\"data\":{\"amount\":true,\"currency\":\"Coins\"}}"))
        XCTAssertEqual(WallMessage.parse("{\"offerzy\":1,\"type\":\"reply\",\"id\":\"b1\",\"data\":{\"handled\":1}}"), .reply(id: "b1", handled: false))
    }

    private func asDictionary(_ message: WallMessage) -> [String: Any] {
        switch message {
        case .ready: return ["type": "ready"]
        case let .open(id, url): return ["type": "open", "url": url].merging(id.map { ["id": $0] } ?? [:]) { a, _ in a }
        case .close: return ["type": "close"]
        case let .reward(amount, currency, offerName): return ["type": "reward", "amount": amount, "currency": currency, "offerName": offerName as Any]
        case let .chrome(background, bottom, lightIcons): return ["type": "chrome", "background": background, "bottom": bottom, "lightIcons": lightIcons]
        case let .failed(reason, message): return ["type": "error", "reason": reason, "message": message]
        case let .reply(id, handled): return ["type": "reply", "id": id, "handled": handled]
        }
    }

    /// nil and NSNull alike, numbers as doubles, so 3 and 3.0 match.
    private func normalised(_ dictionary: [String: Any]) -> [String: Any] {
        dictionary.reduce(into: [:]) { result, pair in
            switch pair.value {
            case is NSNull: break
            case let optional as String?? where optional == .some(nil): break
            case let flag as Bool: result[pair.key] = flag
            case let number as NSNumber where CFGetTypeID(number) == CFBooleanGetTypeID(): result[pair.key] = number.boolValue
            case let number as NSNumber: result[pair.key] = number.doubleValue
            default: result[pair.key] = pair.value
            }
        }
    }
}
