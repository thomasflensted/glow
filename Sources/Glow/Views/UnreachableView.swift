import GlowCore
import SwiftUI

struct UnreachableView: View {
    let reason: String
    @Environment(HomeStore.self) private var store

    var body: some View {
        MessageView(symbol: "wifi.exclamationmark", title: "Can't reach your bridge", detail: reason) {
            HStack {
                Button("Pair Again") { store.unpair() }
                Button("Try Again") { store.reconnect() }
                    .buttonStyle(.glassProminent)
            }
        }
    }
}
