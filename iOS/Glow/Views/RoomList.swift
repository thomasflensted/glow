import GlowCore
import SwiftUI

struct RoomList: View {
    let onOpen: (Room) -> Void
    @Environment(HomeStore.self) private var store

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 10) {
                ForEach(store.home.rooms) { room in
                    RoomCard(room: room) { onOpen(room) }
                }
            }
            .padding()
        }
    }
}
