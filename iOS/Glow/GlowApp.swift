import GlowCore
import SwiftUI
import UIKit

@main
struct GlowApp: App {
    @State private var store = HomeStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                // iOS pauses the event stream in the background, and the events sent meanwhile are lost.
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
                    store.reconnect()
                }
        }
    }
}
