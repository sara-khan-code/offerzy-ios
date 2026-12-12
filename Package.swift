// swift-tools-version:5.9
import PackageDescription

// The Offerzy offerwall for iOS apps. No dependencies.
let package = Package(
    name: "Offerzy",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "Offerzy", targets: ["Offerzy"]),
    ],
    targets: [
        .target(
            name: "Offerzy",
            path: "Sources/Offerzy",
            resources: [.copy("PrivacyInfo.xcprivacy")]
        ),
        .testTarget(
            name: "OfferzyTests",
            dependencies: ["Offerzy"],
            path: "Tests/OfferzyTests",
            resources: [.copy("Resources/bridge-fixtures.json")]
        ),
    ]
)
