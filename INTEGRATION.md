# Offerzy for iOS (test version 0.2)

Opens your Offerzy offerwall inside your app. Your placement key and your
server's postbacks stay exactly as they are.

- iOS 15 and newer, Swift or Objective-C
- No dependencies and no advertising identifier. The SDK stores nothing itself; the
  wall keeps its own web storage (what it has celebrated, for example) on the phone
- A privacy manifest is included

## Add it

Create an Offerwall placement: one works on iOS, Android and the web. Copy
**Integrations → Public key**.
Offers load once its status is **Live**. During review you can send a test
from **Postback** using a test account.

In Xcode: **File → Add Package Dependencies…**, enter
`https://github.com/sara-khan-code/offerzy-ios`, and choose **Up to Next
Minor Version** from `0.2.0`. Add the **Offerzy** library to your app target.

Or in a `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/sara-khan-code/offerzy-ios", .upToNextMinor(from: "0.2.0")),
],
```

## Use it

One call, on the button that opens the wall:

```swift
import Offerzy

// Your own id for the signed-in user: the {user_id} in your postbacks
Offerzy.open(placementKey: "your placement's public key", userId: account.id)
```

It returns `false` when nothing opened; a delegate (below) hears why. In
Objective-C: `[Offerzy openWithPlacementKey:@"…" userId:account.id]`.

Or in steps, when the key and the user are known at different times:

```swift
import Offerzy

final class WallEvents: NSObject, OfferzyDelegate {
    func offerzyDidFail(_ error: OfferzyError) { print(error) }
}

// Keep this property on your app delegate.
let wallEvents = WallEvents()

// At launch, in application(_:didFinishLaunchingWithOptions:)
Offerzy.delegate = wallEvents
Offerzy.configure(placementKey: "your placement's public key")

// After the user signs in: your own id for them, the {user_id} in your postbacks
Offerzy.setUser(account.id)

// On a button
Offerzy.show()
```

When they sign out, `Offerzy.setUser(nil)`. `show()` presents the wall over
the top-most view controller of your active window; to choose one, pass it:
`Offerzy.show(from: viewController)`. It works the same from SwiftUI.

Optional, to keep your app up to date:

```swift
final class RewardsViewController: UIViewController, OfferzyDelegate {
    override func viewDidLoad() {
        super.viewDidLoad()
        Offerzy.delegate = self   // held weakly: the screen owns itself
    }

    func offerzyDidClose() { refreshBalance() }
    func offerzyDidReward(_ reward: OfferzyReward) { toast("+\(reward.amount) \(reward.currency)") }
    func offerzyDidFail(_ error: OfferzyError) { print(error) }
}
```

The SDK holds its delegate weakly: own it from a view controller (as `self`),
or from a `@StateObject` in SwiftUI. A delegate made inside a function is
gone at once, and gets no events.

**Credit users from your postback, never from `offerzyDidReward`.** It's a
notice for the screen: it can arrive before your server gets the postback, so
the balance may not include it yet. It only comes while the wall is open.

| Error | What it means |
|---|---|
| `NOT_CONFIGURED`, `USER_NOT_SET` | `configure` or `setUser` hasn't been called |
| `INVALID_KEY` | check for Live status and copy Integrations → Public key |
| `INVALID_USER_ID` | the id is empty, over 100 characters, or still `{USER_ID}` |
| `OFFLINE`, `LOAD_FAILED` | the wall didn't load; the user sees a Try again button |
| `NO_VIEW_CONTROLLER` | nothing on screen to show the wall from |
| `ALREADY_SHOWING`, `INTERNAL` | the message says what to change |

`error.codeName` is the code as written above; `error.isRetryable` says
whether trying again later may work. As an `NSError`, the domain is
`io.offerzy.sdk`.

`Offerzy.setLogLevel(.debug)` writes what it does to the console, under the
category `Offerzy`.

### Objective-C

```objc
@import Offerzy;

[Offerzy configureWithPlacementKey:@"your placement's public key"];
[Offerzy setUser:account.userId];
Offerzy.delegate = self;   // <OfferzyDelegate>
[Offerzy show];
```

## Not in this version

A test mode, so test with a real placement of your own. Test an app install
offer on a real iPhone before you release: the simulator has no App Store.

## Licence

MIT: see [LICENSE](LICENSE).
