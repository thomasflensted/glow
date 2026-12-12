import GlowCore
import SwiftUI

struct HomeView: View {
    @Binding var expandedRooms: Set<String>
    @Environment(HomeStore.self) private var store
    @State private var contentHeight: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(store.home.rooms) { room in
                    RoomCard(room: room, isExpanded: Binding(
                        get: { expandedRooms.contains(room.id) },
                        set: { expanded in
                            if expanded { expandedRooms.insert(room.id) } else { expandedRooms.remove(room.id) }
                        }
                    ))
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
            .onGeometryChange(for: CGFloat.self, of: \.size.height) { contentHeight = $0 }
        }
        .scrollBounceBehavior(.basedOnSize)
        .frame(height: min(contentHeight, 600))
    }
}
