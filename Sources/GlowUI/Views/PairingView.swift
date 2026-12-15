import GlowCore
import SwiftUI

public struct PairingView: View {
    private struct Attempt: Equatable {
        let host: String?
        let id = UUID()
    }

    @Environment(HomeStore.self) private var store
    @State private var flow = PairingFlow()
    @State private var attempt = Attempt(host: nil)
    @State private var manualHost = ""

    public init() {}

    public var body: some View {
        Group {
            switch flow.step {
            case .searching:
                MessageView(symbol: "dot.radiowaves.left.and.right", title: "Looking for your Hue Bridge…", detail: nil, pulses: true) {
                    EmptyView()
                }
            case .pressButton:
                MessageView(
                    symbol: "hand.point.up.left",
                    title: "Press the button on your bridge",
                    detail: "It's the big round button on top. Glow connects the moment you press it.",
                    pulses: true
                ) {
                    EmptyView()
                }
            case .notFound:
                MessageView(
                    symbol: "wifi.exclamationmark",
                    title: "No bridge found",
                    detail: "Check that your Mac is on the same network as the bridge, or enter the bridge's IP address."
                ) {
                    HStack {
                        TextField("192.168.1.20", text: $manualHost)
                            .textFieldStyle(.roundedBorder)
                            .onSubmit(connectManually)
                        Button("Connect", action: connectManually)
                            .disabled(manualHost.isEmpty)
                    }
                    Button("Search Again") { attempt = Attempt(host: nil) }
                        .buttonStyle(.plain)
                        .foregroundStyle(.tint)
                }
            case .failed(let reason):
                MessageView(symbol: "exclamationmark.triangle", title: "Couldn't connect", detail: reason) {
                    Button("Try Again") { attempt = Attempt(host: nil) }
                        .buttonStyle(.glassProminent)
                }
            }
        }
        .task(id: attempt) {
            let credentials = if let host = attempt.host {
                await flow.pair(host: host)
            } else {
                await flow.search()
            }
            if let credentials {
                store.pair(credentials)
            }
        }
    }

    private func connectManually() {
        attempt = Attempt(host: manualHost.trimmingCharacters(in: .whitespaces))
    }
}
