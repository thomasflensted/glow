import CoreGraphics

/// Where a slider's knob centers, as a fraction of the track's width. The knob travels within the track,
/// so its center never comes closer than half a knob to either end.
func knobCenter(at position: Double, knob: CGFloat, width: CGFloat) -> Double {
    guard width > 0 else { return position }
    return (knob / 2 + position * (width - knob)) / width
}
