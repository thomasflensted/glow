import GlowCore
import SwiftUI

struct ColorBar: View {
    let scale: ColorScale
    let color: LightColor?
    let label: String
    let onChange: (ColorChoice) -> Void

    var body: some View {
        TrackSlider(
            position: color.flatMap(scale.position(of:)),
            label: label,
            valueDescription: color == nil ? "Not set" : "Set",
            onChange: { onChange(scale.choice(at: $0)) }
        ) { _, knobCenter in
            LinearGradient(
                stops: scale.stops.map { Gradient.Stop(color: Color($0.color), location: knobCenter($0.location)) },
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }
}
