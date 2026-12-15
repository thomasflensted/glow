import GlowCore
import SwiftUI

struct LightRow: View {
    let light: Light
    @Environment(HomeStore.self) private var store

    var body: some View {
        VStack(spacing: 4) {
            HStack(spacing: 8) {
                LightOrb(color: light.isOn ? light.displayColor : nil, symbol: "lightbulb.fill", size: 22)
                Text(light.name)
                    .lineLimit(1)
                Spacer(minLength: 8)
                Toggle("\(light.name) power", isOn: Binding(
                    get: { light.isOn },
                    set: { store.set(.power($0), light: light.id) }
                ))
                .toggleStyle(.switch)
                .labelsHidden()
                .controlSize(.mini)
            }

            if let brightness = light.brightness {
                BrightnessBar(
                    value: light.isOn ? brightness : 0,
                    tint: light.isOn ? light.displayColor : nil,
                    label: "\(light.name) brightness"
                ) {
                    store.set(.brightness($0), light: light.id)
                }
            }

            if let scale = light.colorScale {
                ColorBar(scale: scale, color: light.color, label: "\(light.name) color") { choice in
                    if let change = light.change(for: choice) {
                        store.set(change, light: light.id)
                    }
                }
            }
        }
        .padding(10)
        .background(.fill.quinary, in: .rect(cornerRadius: 14))
    }
}
