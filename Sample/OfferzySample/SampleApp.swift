#if DEBUG
@_spi(OfferzyDebug) import Offerzy
#else
import Offerzy
#endif
import SwiftUI

/// Offerzy's sample app. Set your placement's public key below, or OFFERZY_KEY in the scheme's environment.
@main
struct SampleApp: App {
    init() {
        let env = ProcessInfo.processInfo.environment
        #if DEBUG
        // Working on the SDK: a wall on this Mac, such as http://127.0.0.1:5176.
        if let wall = env["OFFERZY_WALL"], !wall.isEmpty { OfferzyDebug.useWall(wall) }
        #endif
        Offerzy.setLogLevel(.debug)
        Offerzy.configure(placementKey: env["OFFERZY_KEY"] ?? "YOUR_PUBLIC_KEY")
        Offerzy.setUser(env["OFFERZY_USER"] ?? "sample-user-1")
    }

    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

/// What the wall said, in order, for the screen and the UI tests.
final class Events: NSObject, ObservableObject, OfferzyDelegate {
    @Published var lines: [String] = []

    func offerzyDidOpen() { lines.append("opened") }
    func offerzyDidClose() { lines.append("closed") }
    func offerzyDidReward(_ reward: OfferzyReward) { lines.append("reward \(reward.amount) \(reward.currency)") }
    func offerzyDidFail(_ error: OfferzyError) { lines.append("error \(error.codeName)") }
}

struct ContentView: View {
    @StateObject private var events = Events()

    var body: some View {
        VStack(spacing: 16) {
            Text("Offerzy sample").font(.title2.bold())
            Text("SDK \(Offerzy.version)").foregroundStyle(.secondary)
            Button("Show offerwall") { Offerzy.show() }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("show")
            HStack {
                Button("Sign out") { Offerzy.setUser(nil) }.accessibilityIdentifier("signOut")
                Button("Sign in") { Offerzy.setUser("sample-user-1") }.accessibilityIdentifier("signIn")
            }
            // Shows the wall, then closes it from the app 5 seconds later.
            Button("Show, close in 5 s") {
                Offerzy.show()
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) { Offerzy.close() }
            }
            .accessibilityIdentifier("showThenClose")
            // Shows the wall, then signs the user out 5 seconds later, as when their session expires.
            Button("Show, sign out in 5 s") {
                Offerzy.show()
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) { Offerzy.setUser(nil) }
            }
            .accessibilityIdentifier("showThenSignOut")
            // Shows the wall, then opens it for someone else 5 seconds later: the first one closes, then theirs opens.
            Button("Show, switch user in 5 s") {
                Offerzy.show()
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    Offerzy.setUser("sample-user-2")
                    Offerzy.show()
                }
            }
            .accessibilityIdentifier("showThenSwitchUser")
            Text(events.lines.isEmpty ? "No events yet" : events.lines.joined(separator: ", "))
                .font(.footnote.monospaced())
                .multilineTextAlignment(.center)
                .accessibilityIdentifier("events")
        }
        .padding()
        .onAppear { Offerzy.delegate = events }
    }
}
