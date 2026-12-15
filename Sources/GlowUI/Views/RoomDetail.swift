import GlowCore
import SwiftUI

public struct RoomDetail: View {
    let room: Room
    /// nil where the surrounding navigation has its own way back.
    let onClose: (() -> Void)?
    @Environment(HomeStore.self) private var store
    @State private var showsLights = false

    public init(room: Room, onClose: (() -> Void)? = nil) {
        self.room = room
        self.onClose = onClose
    }

    public var body: some View {
        let lights = store.home.lights(in: room)
        let summary = RoomSummary(lights: lights)

        VStack(spacing: 6) {
            HStack(spacing: 10) {
                if let onClose {
                    Button(action: onClose) {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .frame(width: 28, height: 32)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.borderless)
                    .padding(.leading, -6)
                    .accessibilityLabel("Back")
                    .keyboardShortcut(.leftArrow, modifiers: .command)
                    .help("All rooms")
                }

                HStack(spacing: 10) {
                    LightOrb(color: summary.color, symbol: room.symbolName, size: 32)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(room.name)
                            .font(.headline)
                        Text(summary.status)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)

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

            if !room.scenes.isEmpty {
                SceneRow(scenes: room.scenes) { store.recall($0) }
                    .padding(.top, 8)
            }

            if room.opensToShowLights {
                Button {
                    withAnimation(Motion.resize) { showsLights.toggle() }
                } label: {
                    HStack(spacing: 4) {
                        Text("\(lights.count) lights")
                        Image(systemName: "chevron.right")
                            .font(.caption2.weight(.bold))
                            .rotationEffect(.degrees(showsLights ? 90 : 0))
                        Spacer(minLength: 0)
                    }
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
                .accessibilityHint(showsLights ? "Hides lights" : "Shows lights")

                if showsLights {
                    VStack(spacing: 6) {
                        ForEach(lights) { light in
                            LightRow(light: light)
                        }
                    }
                    .transition(.opacity)
                }
            }
        }
        .padding(12)
        .background(.fill.quaternary, in: .rect(cornerRadius: 18))
    }
}
