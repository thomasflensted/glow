import AppKit
import Testing
@testable import GlowCore

struct RoomSymbolTests {
    @Test func roomsUseTheTypeChosenInTheHueApp() {
        #expect(Room.symbolName(forArchetype: "bedroom") == "bed.double.fill")
        #expect(Room.symbolName(forArchetype: "something_new") == Room.defaultSymbol)
    }

    @Test func everySymbolExists() {
        for symbol in Array(Room.symbolsByArchetype.values) + [Room.defaultSymbol] {
            #expect(NSImage(systemSymbolName: symbol, accessibilityDescription: nil) != nil, "\(symbol)")
        }
    }
}
