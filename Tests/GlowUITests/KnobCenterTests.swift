import Testing
@testable import GlowUI

struct KnobCenterTests {
    @Test func theKnobStaysWithinTheTrackAtBothEnds() {
        #expect(knobCenter(at: 0, knob: 20, width: 200) == 0.05)
        #expect(knobCenter(at: 1, knob: 20, width: 200) == 0.95)
    }

    @Test func theMiddleStaysInTheMiddle() {
        #expect(knobCenter(at: 0.5, knob: 20, width: 200) == 0.5)
    }
}
