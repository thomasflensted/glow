import GlowCore
import SwiftUI

struct PopoverRoot: View {
    let store: HomeStore
    let navigation: Navigation
    let onSizeChange: (CGSize) -> Void

    var body: some View {
        ContentView()
            .environment(store)
            .environment(navigation)
            .fixedSize()
            .glassEffect(.regular, in: .rect(cornerRadius: PanelShape.cornerRadius, style: .continuous))
            .onGeometryChange(for: CGSize.self, of: \.size, action: onSizeChange)
            // The panel shows only the top-left part of the view it hosts this in.
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
