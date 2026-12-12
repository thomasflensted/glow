import AppKit
import GlowCore
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = HomeStore()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var panel: StatusPanel?
    /// Reported by the content as it lays out, which first happens before the panel exists.
    private var contentSize: CGSize = .zero

    func applicationDidFinishLaunching(_ notification: Notification) {
        let content = NSHostingView(rootView: PopoverRoot(store: store) { [weak self] size in
            self?.contentSize = size
            self?.place()
        })
        content.sizingOptions = []
        let panel = StatusPanel(content: content)
        panel.onResignKey = { [weak self] in self?.closePanel() }
        self.panel = panel

        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePanel)
        trackStatusIcon()
        closePanelOnEscape()
        // At launch the icon only gets its place in the menu bar after the panel may already be showing.
        NotificationCenter.default.addObserver(
            self, selector: #selector(iconMoved), name: NSWindow.didMoveNotification, object: statusItem.button?.window
        )

        if !LoginItem.launchedAtLogin {
            showPanel()
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        showPanel()
        return false
    }

    @objc private func togglePanel() {
        if panel?.isVisible == true {
            closePanel()
        } else {
            showPanel()
        }
    }

    private func showPanel() {
        place()
        panel?.makeKeyAndOrderFront(nil)
        statusItem.button?.highlight(true)
    }

    @objc private func iconMoved() {
        place()
    }

    private func closePanel() {
        panel?.orderOut(nil)
        statusItem.button?.highlight(false)
    }

    private func place() {
        guard let panel, let iconWindow = statusItem.button?.window, let screen = iconWindow.screen else { return }
        panel.setFrame(PanelPlacement.frame(size: contentSize, below: iconWindow.frame, within: screen.frame), display: true)
        panel.invalidateShadow()
    }

    private func closePanelOnEscape() {
        let escape: UInt16 = 53
        _ = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let isEscape = event.keyCode == escape
            let closed = MainActor.assumeIsolated {
                guard isEscape, let self, self.panel?.isVisible == true else { return false }
                self.closePanel()
                return true
            }
            return closed ? nil : event
        }
    }

    private func trackStatusIcon() {
        withObservationTracking {
            let symbol = store.home.anyLightOn ? "lightbulb.max.fill" : "lightbulb.max"
            statusItem.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Glow")
        } onChange: {
            Task { @MainActor in self.trackStatusIcon() }
        }
    }
}
