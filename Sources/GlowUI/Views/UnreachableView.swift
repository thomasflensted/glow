import GlowCore
import SwiftUI

public struct UnreachableView: View {
    let reason: String
    @Environment(HomeStore.self) private var store

    public init(reason: String) {
        self.reason = reason
    }

    public var body: some View {
        MessageView(symbol: "wifi.exclamationmark", title: "Can't reach your bridge", detail: reason) {
            HStack {
                Button("Pair Again") { store.unpair() }
                Button("Try Again") { store.reconnect() }
                    .buttonStyle(.glassProminent)
            }
        }
    }
}
