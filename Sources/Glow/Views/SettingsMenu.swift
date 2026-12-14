import SwiftUI

struct SettingsMenu: View {
    @State private var opensAtLogin = LoginItem.isEnabled

    var body: some View {
        Menu {
            Toggle("Open at Login", isOn: Binding(
                get: { opensAtLogin },
                set: { enabled in
                    LoginItem.setEnabled(enabled)
                    opensAtLogin = LoginItem.isEnabled
                }
            ))
            Divider()
            Button("Quit Glow") { NSApplication.shared.terminate(nil) }
                .keyboardShortcut("q")
        } label: {
            Image(systemName: "ellipsis")
                .font(.body.weight(.medium))
                .frame(width: 26, height: 26)
                .contentShape(.circle)
        }
        .menuStyle(.button)
        .buttonStyle(.borderless)
        .menuIndicator(.hidden)
        .fixedSize()
        .accessibilityLabel("Settings")
    }
}
