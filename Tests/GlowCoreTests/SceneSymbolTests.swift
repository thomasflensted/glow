import Testing
@testable import GlowCore

struct SceneSymbolTests {
    @Test(arguments: [
        ("Reading", "book.fill"),
        ("Nightlight", "moon.fill"),
        ("Dimmed", "sun.min.fill"),
        ("Bright", "sun.max.fill"),
        ("Concentrate", "brain.head.profile"),
        ("Energize", "bolt.fill"),
        ("Relax", "cup.and.saucer.fill"),
        ("Movie night", "tv.fill"),
        ("Tropical twilight", "sparkles"),
    ])
    func scenesGetASymbolFromTheirName(name: String, symbol: String) {
        #expect(RoomScene(id: "s", name: name, isActive: false, colors: []).symbolName == symbol)
    }
}
