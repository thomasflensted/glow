import AppKit
import GlowCore
import GlowUI
import SwiftUI

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let store = HomeStore()
    private let navigation = Navigation()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private var panel: StatusPanel?
    /// Reported by the content as it lays out, which first happens before the panel exists.
    private var contentSize: CGSize = .zero
    private var settling: Task<Void, Never>?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let content = NSHostingView(rootView: PopoverRoot(store: store, navigation: navigation) { [weak self] size in
            self?.resize(to: size)
        })
        content.sizingOptions = []
        let panel = StatusPanel(content: content)
        panel.onResignKey = { [weak self] in self?.closePanel() }
        self.panel = panel

        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePanel)
        trackStatusIcon()
        closePanelOnEscape()
        // Sleep keeps the event stream's connection alive, but the events sent while asleep are lost.
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil
        )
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

    @objc private func didWake() {
        store.reconnect()
    }

    private func closePanel() {
        panel?.orderOut(nil)
        statusItem.button?.highlight(false)
        navigation.openRoomID = nil
    }

    /// The content reports its new size before it animates there: grow at once so nothing is clipped,
    /// and shrink, and redraw the shadow, only once the animation has come to rest.
    private func resize(to size: CGSize) {
        contentSize = size
        if let panel, size.height > panel.frame.height {
            place()
        }
        settling?.cancel()
        settling = Task {
            try? await Task.sleep(for: Motion.resizeSettleTime)
            if !Task.isCancelled { place() }
        }
    }

    private func place() {
        guard let panel, let iconWindow = statusItem.button?.window, let screen = iconWindow.screen else { return }
        panel.setContentCanvas(size: screen.frame.size)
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
            let symbol = store.home.anyLightOn ? "lightbulb.fill" : "lightbulb"
            statusItem.button?.image = NSImage(systemSymbolName: symbol, accessibilityDescription: "Glow")
        } onChange: {
            Task { @MainActor in self.trackStatusIcon() }
        }
    }
}
