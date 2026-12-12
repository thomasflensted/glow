import CoreGraphics
import Testing
@testable import GlowCore

struct PanelPlacementTests {
    let screen = CGRect(x: 0, y: 0, width: 1512, height: 944)
    let size = CGSize(width: 340, height: 400)

    @Test func thePanelHangsCenteredBelowTheIcon() {
        let icon = CGRect(x: 1000, y: 950, width: 30, height: 24)
        let frame = PanelPlacement.frame(size: size, below: icon, within: screen)
        #expect(frame == CGRect(x: 845, y: 950 - PanelPlacement.gap - 400, width: 340, height: 400))
    }

    @Test func thePanelStaysOnScreenNearTheEdge() {
        let icon = CGRect(x: 1480, y: 950, width: 30, height: 24)
        let frame = PanelPlacement.frame(size: size, below: icon, within: screen)
        #expect(frame.maxX == screen.maxX - PanelPlacement.margin)
    }
}
