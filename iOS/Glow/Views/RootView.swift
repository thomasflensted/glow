import GlowCore
import GlowUI
import SwiftUI

struct RootView: View {
    @Environment(HomeStore.self) private var store
    @State private var path: [Room.ID] = []

    var body: some View {
        NavigationStack(path: $path) {
            Group {
                switch store.phase {
                case .needsPairing:
                    PairingView()
                case .connecting:
                    ProgressView()
                case .ready:
                    RoomList { path.append($0.id) }
                case .unreachable(let reason):
                    UnreachableView(reason: reason)
                }
            }
            .navigationTitle("Glow")
            .toolbar {
                if store.phase == .ready {
                    Button {
                        store.setAllLights(on: !store.home.anyLightOn)
                    } label: {
                        Image(systemName: store.home.anyLightOn ? "lightbulb.fill" : "lightbulb")
                    }
                    .accessibilityLabel(store.home.anyLightOn ? "Turn everything off" : "Turn everything on")
                }
            }
            .navigationDestination(for: Room.ID.self) { id in
                if let room = store.home.rooms.first(where: { $0.id == id }) {
                    ScrollView {
                        RoomDetail(room: room)
                            .padding()
                    }
                    .navigationTitle(room.name)
                    .navigationBarTitleDisplayMode(.inline)
                }
            }
        }
    }
}
