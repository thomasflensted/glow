import GlowCore
import GlowUI
import SwiftUI

struct HomeView: View {
    @Binding var openRoomID: String?
    @Environment(HomeStore.self) private var store
    @State private var contentHeight: CGFloat = 0

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 4)

    var body: some View {
        ScrollView {
            // While one view replaces the other both are present; overlap them so the content doesn't grow
            // to both their heights.
            ZStack(alignment: .top) {
                if let room = store.home.rooms.first(where: { $0.id == openRoomID }) {
                    RoomDetail(room: room) { open(nil) }
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                } else {
                    LazyVGrid(columns: columns, spacing: 8) {
                        ForEach(store.home.rooms) { room in
                            RoomTile(room: room) { open(room.id) }
                        }
                    }
                    .transition(.move(edge: .leading).combined(with: .opacity))
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
            .onGeometryChange(for: CGFloat.self, of: \.size.height) { height in
                withAnimation(Motion.resize) { contentHeight = height }
            }
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: min(contentHeight, 600))
    }

    private func open(_ roomID: String?) {
        withAnimation(Motion.resize) { openRoomID = roomID }
    }
}
