# Offerzy iOS SDK

The Offerzy offerwall for iOS apps: a Swift package that opens the hosted
wall (offerwall.offerzy.io) in a web view of its own, and offers in Safari
over it. Publishers: see [INTEGRATION.md](INTEGRATION.md).

The same calls, errors and events as Offerzy's Android SDK.

| Path | What it is |
|---|---|
| `Sources/Offerzy` | the SDK: `Offerzy.swift` and `Types.swift` are its public face, `Internal/` the rest |
| `Sources/Offerzy/PrivacyInfo.xcprivacy` | what the SDK collects, for the app's privacy report |
| `Tests/OfferzyTests` | unit tests, with a copy of the wall's bridge fixtures |
| `Sample` | a SwiftUI sample app (with an Objective-C file that checks the Objective-C names) and its UI tests; `xcodegen` there rebuilds the project from `project.yml` |

## Test

```sh
# Unit tests
xcodebuild -scheme Offerzy -destination 'platform=iOS Simulator,name=iPhone 17' test
```

The sample's UI tests drive the SDK against a running wall: set
`TEST_RUNNER_OFFERZY_WALL`, `TEST_RUNNER_OFFERZY_KEY` (a live placement's
public key) and `TEST_RUNNER_OFFERZY_OFFER` (an offer's name that shows on
iPhones), then run the `OfferzySample` scheme's tests. In a debug build,
`@_spi(OfferzyDebug) import Offerzy` and `OfferzyDebug.useWall(_:)` point the
SDK at another wall.

## Release

A version is a git tag (`0.1.0`), and `Offerzy.version` in `Offerzy.swift`
must say the same. Published tags never change.

## Licence

MIT, © Zyrova Labs (SMC-Private) Limited: see [LICENSE](LICENSE). The licence
covers the code only, not the Offerzy name or logo.
