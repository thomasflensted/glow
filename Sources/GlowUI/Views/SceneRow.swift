import GlowCore
import SwiftUI

struct SceneRow: View {
    let scenes: [RoomScene]
    let onRecall: (RoomScene) -> Void

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 10) {
                ForEach(scenes) { scene in
                    Button { onRecall(scene) } label: {
                        LightOrb(color: scene.isActive ? scene.displayColor : nil, symbol: scene.symbolName, size: 30)
                            .contentShape(.circle)
                    }
                    .buttonStyle(.plain)
                    .help(scene.name)
                    .accessibilityLabel(scene.name)
                    .accessibilityAddTraits(scene.isActive ? .isSelected : [])
                }
            }
        }
        .scrollIndicators(.never)
    }
}
