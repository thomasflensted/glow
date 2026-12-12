import AppKit

/// Takes focus without activating the app, so the first click always reaches the controls and menus;
/// macOS often declines to activate an app that only lives in the menu bar.
final class StatusPanel: NSPanel {
    var onResignKey: (() -> Void)?

    init(content: NSView) {
        super.init(
            contentRect: .zero,
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )
        contentView = content
        isFloatingPanel = true
        level = .statusBar
        backgroundColor = .clear
        isOpaque = false
        hasShadow = true
        hidesOnDeactivate = false
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .transient]
    }

    override var canBecomeKey: Bool {
        true
    }

    override func resignKey() {
        super.resignKey()
        onResignKey?()
    }
}
