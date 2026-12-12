import GlowCore
import SwiftUI

struct RoomCard: View {
    let room: Room
    @Binding var isExpanded: Bool
    @Environment(HomeStore.self) private var store

    var body: some View {
        let lights = store.home.lights(in: room)
        let summary = RoomSummary(lights: lights)

        VStack(spacing: 6) {
            HStack(spacing: 10) {
                if room.opensToShowLights {
                    Button {
                        withAnimation(.snappy(duration: 0.2)) { isExpanded.toggle() }
                    } label: {
                        header(summary, showsChevron: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(room.name), \(summary.status)")
                    .accessibilityHint(isExpanded ? "Hides lights" : "Shows lights")
                } else {
                    header(summary, showsChevron: false)
                        .accessibilityElement(children: .combine)
                }

                Toggle("\(room.name) power", isOn: Binding(
                    get: { summary.isOn },
                    set: { store.set(.power($0), room: room) }
                ))
                .toggleStyle(.switch)
                .labelsHidden()
                .controlSize(.small)
            }
            .padding(.bottom, 4)

            BrightnessBar(value: summary.brightness, tint: summary.color, label: "\(room.name) brightness") {
                store.set(.brightness($0), room: room)
            }

            if let scale = ColorScale(lights: lights) {
                ColorBar(scale: scale, color: summary.referenceColor, label: "\(room.name) color") {
                    store.setColor($0, room: room)
                }
            }

            if isExpanded, room.opensToShowLights {
                VStack(spacing: 6) {
                    ForEach(lights) { light in
                        LightRow(light: light)
                    }
                }
                .padding(.top, 6)
                .transition(.opacity)
            }
        }
        .padding(12)
        .background(.fill.quaternary, in: .rect(cornerRadius: 18))
    }

    private func header(_ summary: RoomSummary, showsChevron: Bool) -> some View {
        HStack(spacing: 10) {
            LightOrb(color: summary.color, symbol: room.symbolName, size: 32)
            VStack(alignment: .leading, spacing: 1) {
                Text(room.name)
                    .font(.headline)
                Text(summary.status)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.tertiary)
                    .rotationEffect(.degrees(isExpanded ? 90 : 0))
            }
            Spacer(minLength: 0)
        }
        .contentShape(.rect)
    }
}
