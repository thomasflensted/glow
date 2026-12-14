import AppKit

/// Takes focus without activating the app, so the first click always reaches the controls and menus;
/// macOS often declines to activate an app that only lives in the menu bar.
final class StatusPanel: NSPanel {
    var onResignKey: (() -> Void)?
    private let content: NSView

    init(content: NSView) {
        self.content = content
        super.init(
            contentRect: .zero,
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        let canvas = TopPinnedView()
        canvas.addSubview(content)
        // The window's shadow follows everything drawn in it, and the glass also draws faintly outside its shape.
        canvas.wantsLayer = true
        canvas.layer?.cornerRadius = PanelShape.cornerRadius
        canvas.layer?.cornerCurve = .continuous
        canvas.layer?.masksToBounds = true
        contentView = canvas
        isFloatingPanel = true
        level = .statusBar
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        hidesOnDeactivate = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
    }

    /// Resizing the content makes it draw out of place for a frame, until it lays out again. So it keeps
    /// one size, large enough for any panel on the screen, and resizing the panel only shows more or less of it.
    func setContentCanvas(size: CGSize) {
        content.setFrameSize(size)
    }

    override var canBecomeKey: Bool {
        true
    }

    override func resignKey() {
        super.resignKey()
        onResignKey?()
    }
}

/// Keeps its subviews' positions measured from the top, so they stay put as the panel resizes from the bottom.
private final class TopPinnedView: NSView {
    override var isFlipped: Bool {
        true
    }
}
