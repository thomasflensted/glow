import GlowCore
import SwiftUI

struct PopoverRoot: View {
    let store: HomeStore
    let onSizeChange: (CGSize) -> Void

    var body: some View {
        ContentView()
            .environment(store)
            .fixedSize()
            .glassEffect(.regular, in: .rect(cornerRadius: 24))
            .onGeometryChange(for: CGSize.self, of: \.size, action: onSizeChange)
            // The panel shows only the top-left part of the view it hosts this in.
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }
}
