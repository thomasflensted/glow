import SwiftUI

/// A thin track with a knob. The track is inset by half a knob, so the knob's center spans it exactly.
struct TrackSlider<Track: View>: View {
    /// 0–1, or nil to hide the knob.
    let position: Double?
    let label: String
    let valueDescription: String
    let onChange: (Double) -> Void
    @ViewBuilder let track: (_ shownPosition: Double?) -> Track

    @State private var dragPosition: Double?

    private let knob: CGFloat = 16

    var body: some View {
        GeometryReader { geometry in
            let shown = dragPosition ?? position
            ZStack(alignment: .leading) {
                track(shown)
                    .frame(height: 6)
                    .clipShape(.capsule)
                    .padding(.horizontal, knob / 2)
                if let shown {
                    Circle()
                        .fill(.white)
                        .shadow(color: .black.opacity(0.25), radius: 1.5, y: 0.5)
                        .frame(width: knob, height: knob)
                        .offset(x: (geometry.size.width - knob) * shown)
                }
            }
            .frame(maxHeight: .infinity)
            .contentShape(.rect)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { drag in
                        let new = ((drag.location.x - knob / 2) / (geometry.size.width - knob)).clamped(to: 0...1)
                        guard new != dragPosition else { return }
                        dragPosition = new
                        onChange(new)
                    }
                    .onEnded { _ in dragPosition = nil }
            )
        }
        .frame(height: 20)
        .accessibilityElement()
        .accessibilityLabel(label)
        .accessibilityValue(valueDescription)
        .accessibilityAdjustableAction { direction in
            let current = position ?? 0.5
            switch direction {
            case .increment: onChange((current + 0.1).clamped(to: 0...1))
            case .decrement: onChange((current - 0.1).clamped(to: 0...1))
            @unknown default: break
            }
        }
    }
}
