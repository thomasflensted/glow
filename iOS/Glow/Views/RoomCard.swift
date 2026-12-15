import GlowCore
import GlowUI
import SwiftUI

struct RoomCard: View {
    let room: Room
    let onOpen: () -> Void
    @Environment(HomeStore.self) private var store

    var body: some View {
        let summary = RoomSummary(lights: store.home.lights(in: room))

        HStack(spacing: 14) {
            Button {
                store.set(.power(!summary.isOn), room: room)
            } label: {
                LightOrb(color: summary.color, symbol: room.symbolName, size: 44)
                    .contentShape(.circle)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(summary.isOn ? "Turn \(room.name) off" : "Turn \(room.name) on")

            Button(action: onOpen) {
                HStack(spacing: 14) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(room.name)
                            .font(.headline)
                        Text(summary.status)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                .frame(maxHeight: .infinity)
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint("Opens room settings")
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(14)
        .background(.fill.quaternary, in: .rect(cornerRadius: 20))
    }
}
