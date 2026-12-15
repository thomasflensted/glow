import GlowCore
import SwiftUI

struct BrightnessBar: View {
    /// 0–100, 0 meaning off.
    let value: Double
    /// nil when off.
    let tint: RGB?
    let label: String
    let onChange: (Double) -> Void

    var body: some View {
        TrackSlider(
            position: value / 100,
            label: label,
            valueDescription: "\(Int(value.rounded())) percent",
            onChange: { onChange(($0 * 100).rounded()) }
        ) { shown, knobCenter in
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle().fill(.fill.tertiary)
                    Rectangle()
                        .fill(tint.map { Color($0) } ?? .secondary)
                        .frame(width: geometry.size.width * (shown.map(knobCenter) ?? 0))
                }
            }
        }
    }
}
