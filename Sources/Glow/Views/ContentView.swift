import GlowCore
import GlowUI
import SwiftUI

struct ContentView: View {
    @Environment(HomeStore.self) private var store
    @Environment(Navigation.self) private var navigation

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Glow")
                    .font(.title3.weight(.semibold))
                Spacer()
                if store.phase == .ready {
                    Toggle("All lights", isOn: Binding(
                        get: { store.home.anyLightOn },
                        set: { store.setAllLights(on: $0) }
                    ))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .controlSize(.small)
                    .help(store.home.anyLightOn ? "Turn everything off" : "Turn everything on")
                }
                SettingsMenu()
            }
            .padding(.horizontal, 16)
            .padding(.top, 14)
            .padding(.bottom, 10)

            switch store.phase {
            case .needsPairing:
                PairingView()
            case .connecting:
                ProgressView()
                    .controlSize(.small)
                    .padding(40)
            case .ready:
                HomeView(openRoomID: Bindable(navigation).openRoomID)
            case .unreachable(let reason):
                UnreachableView(reason: reason)
            }
        }
        .frame(width: 340)
    }
}
