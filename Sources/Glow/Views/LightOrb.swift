import GlowCore
import SwiftUI

struct LightOrb: View {
    /// nil when off.
    let color: RGB?
    let symbol: String
    let size: CGFloat

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.42, weight: .semibold))
            .foregroundStyle(color == nil ? Color.secondary : Color.black.opacity(0.6))
            .frame(width: size, height: size)
            .background(color.map { Color($0) } ?? Color.secondary.opacity(0.18), in: .circle)
            .animation(.easeOut(duration: 0.2), value: color)
            .accessibilityHidden(true)
    }
}
