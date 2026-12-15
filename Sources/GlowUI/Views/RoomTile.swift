import GlowCore
import SwiftUI

public struct RoomTile: View {
    let room: Room
    let onOpen: () -> Void
    @Environment(HomeStore.self) private var store

    public init(room: Room, onOpen: @escaping () -> Void) {
        self.room = room
        self.onOpen = onOpen
    }

    public var body: some View {
        let summary = RoomSummary(lights: store.home.lights(in: room))

        Button(action: onOpen) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    VStack(spacing: 6) {
                        LightOrb(color: summary.color, symbol: room.symbolName, size: 30)
                        Text(room.name)
                            .font(.caption.weight(.medium))
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .padding(6)
                }
                .background(.fill.quaternary, in: .rect(cornerRadius: 16))
                .contentShape(.rect(cornerRadius: 16))
        }
        .buttonStyle(.plain)
        .help("\(room.name): \(summary.status)")
        .accessibilityLabel("\(room.name), \(summary.status)")
        .accessibilityHint("Opens room settings")
    }
}
