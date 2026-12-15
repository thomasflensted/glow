import SwiftUI

/// A thin track with a knob that travels within it. The track draws what it shows where the knob centers.
struct TrackSlider<Track: View>: View {
    /// 0–1, or nil to hide the knob.
    let position: Double?
    let label: String
    let valueDescription: String
    let onChange: (Double) -> Void
    /// Given the shown position, and where a position puts the knob's center as a fraction of the track's width.
    @ViewBuilder let track: (_ shownPosition: Double?, _ knobCenter: @escaping (Double) -> Double) -> Track

    @State private var dragPosition: Double?

    #if os(iOS)
    /// Fingers need about 44 points to hit a control.
    private let knob: CGFloat = 28
    private let height: CGFloat = 44
    private let trackHeight: CGFloat = 8
    #else
    private let knob: CGFloat = 16
    private let height: CGFloat = 20
    private let trackHeight: CGFloat = 6
    #endif

    var body: some View {
        GeometryReader { geometry in
            let shown = dragPosition ?? position
            ZStack(alignment: .leading) {
                track(shown) { knobCenter(at: $0, knob: knob, width: geometry.size.width) }
                    .frame(height: trackHeight)
                    .clipShape(.capsule)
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
        .frame(height: height)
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
