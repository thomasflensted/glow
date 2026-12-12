import AppKit
import Testing
@testable import GlowCore

struct ColorScaleTests {
    let both = ColorScale(whites: .standard, hasHues: true)

    @Test func whitesComeFirstThenHues() throws {
        let scale = try #require(both)
        #expect(scale.choice(at: 0) == .white(mirek: 500))
        #expect(scale.choice(at: 0.29) == .white(mirek: MirekRange.standard.mirek(at: 0.29 / 0.3)))
        #expect(scale.choice(at: 0.3) == .hue(ColorScale.firstHue))
        guard case .hue(let wrapped) = scale.choice(at: 0.65) else { Issue.record("expected a hue"); return }
        #expect(abs(wrapped - (ColorScale.firstHue - 0.5)) < 0.0001)
    }

    @Test func positionsMapBackOntoTheSameSection() throws {
        let scale = try #require(both)
        #expect(scale.position(of: .temperature(mirek: 153)) == 0.3)
        let red = try #require(scale.position(of: .xy(ColorMath.xy(hue: 0))))
        #expect(abs(red - (0.3 + (1 - ColorScale.firstHue) * 0.7)) < 0.01)
    }

    @Test func aWhiteOnlyScaleIsAllWhite() throws {
        let scale = try #require(ColorScale(whites: .standard, hasHues: false))
        #expect(scale.choice(at: 1) == .white(mirek: 153))
        #expect(scale.position(of: .xy(XY(x: 0.3, y: 0.3))) == nil)
    }

    @Test func aHueOnlyScaleIsAllHue() throws {
        let scale = try #require(ColorScale(whites: nil, hasHues: true))
        #expect(scale.choice(at: 0) == .hue(ColorScale.firstHue))
    }

    @Test func coolWhiteBlendsIntoTheFirstHueWithoutAHardEdge() throws {
        let stops = try #require(both).stops
        let locations = stops.map(\.location)
        #expect(Set(locations).count == locations.count)
    }

    @Test func lightsWithoutColorOrWhiteHaveNoScale() {
        #expect(ColorScale(whites: nil, hasHues: false) == nil)
    }

    @Test func aRoomScaleSpansEveryLightsWhites() {
        let lights = [
            Light.fixture(supportsColor: false, mirekRange: MirekRange(warmest: 454, coolest: 153)),
            Light.fixture(supportsColor: false, mirekRange: MirekRange(warmest: 500, coolest: 200)),
        ]
        #expect(ColorScale(lights: lights) == ColorScale(whites: .standard, hasHues: false))
    }
}

struct ColorChoiceTests {
    let whiteBulb = Light.fixture(supportsColor: false, mirekRange: .standard)

    @Test func aHuePickedForAWhiteBulbBecomesAMatchingWarmth() throws {
        let orange = try #require(whiteBulb.change(for: .hue(0.08)))
        let blue = try #require(whiteBulb.change(for: .hue(0.6)))
        #expect(orange == .temperature(mirek: 500))
        #expect(blue == .temperature(mirek: 154))
    }

    @Test func aWhitePickedForAColorOnlyBulbBecomesTheMatchingColor() {
        let colorOnly = Light.fixture(supportsColor: true, mirekRange: nil)
        #expect(colorOnly.change(for: .white(mirek: 300)) == .color(ColorMath.xy(ColorMath.rgb(mirek: 300))))
    }

    @Test func aPlainBulbCantChangeColor() {
        #expect(Light.fixture(supportsColor: false).change(for: .hue(0.5)) == nil)
    }
}

struct RoomColorPlanTests {
    let colorBulb = Light.fixture(id: "c", mirekRange: .standard)
    let whiteBulb = Light.fixture(id: "w", supportsColor: false, mirekRange: .standard)

    @Test func aHueGoesToTheGroupAndWhiteBulbsGetTheirOwnWarmth() {
        let plan = RoomColorPlan(choice: .hue(0.6), lights: [colorBulb, whiteBulb])
        #expect(plan.shared == LightChange.color(ColorMath.xy(hue: 0.6)).patch)
        #expect(plan.individual == ["w": LightChange.temperature(mirek: 154).patch])
    }

    @Test func aWhiteSuitsEveryBulbSoTheGroupGetsItAll() {
        let plan = RoomColorPlan(choice: .white(mirek: 300), lights: [colorBulb, whiteBulb])
        #expect(plan.shared == LightChange.temperature(mirek: 300).patch)
        #expect(plan.individual.isEmpty)
    }

    @Test func eachLightGetsItsOwnPatchOrTheSharedOne() {
        let plan = RoomColorPlan(choice: .hue(0.6), lights: [colorBulb, whiteBulb])
        #expect(plan.patch(for: "w") == LightChange.temperature(mirek: 154).patch)
        #expect(plan.patch(for: "c") == plan.shared)
    }
}

struct WarmthTests {
    @Test(arguments: [(0.08, 0.0), (0.58, 1.0), (0.33, 0.5)])
    func orangeIsWarmestAndAzureCoolest(hue: Double, expected: Double) {
        #expect(abs(ColorMath.coolness(ofHue: hue) - expected) < 0.01)
    }
}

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
