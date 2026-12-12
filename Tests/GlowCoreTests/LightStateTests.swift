import Testing
@testable import GlowCore

struct LightChangeTests {
    @Test func brightnessAboveZeroTurnsTheLightOn() {
        #expect(LightChange.brightness(40).patch == StatePatch(isOn: true, brightness: 40))
    }

    @Test func brightnessAtZeroTurnsTheLightOff() {
        #expect(LightChange.brightness(0).patch == StatePatch(isOn: false))
    }

    @Test func pickingAColorTurnsTheLightOn() {
        let xy = XY(x: 0.2, y: 0.3)
        #expect(LightChange.color(xy).patch == StatePatch(isOn: true, color: .xy(xy)))
        #expect(LightChange.temperature(mirek: 300).patch == StatePatch(isOn: true, color: .temperature(mirek: 300)))
    }
}

struct StatePatchTests {
    @Test func newerFieldsWinAndOlderFieldsSurvive() {
        let older = StatePatch(isOn: true, brightness: 20)
        let newer = StatePatch(brightness: 60, color: .temperature(mirek: 300))
        #expect(older.merging(newer) == StatePatch(isOn: true, brightness: 60, color: .temperature(mirek: 300)))
    }
}

struct LightTests {
    @Test func applyingAPatchUpdatesTheGivenFields() {
        var light = Light.fixture(isOn: false, brightness: 10)
        light.apply(StatePatch(isOn: true, brightness: 70))
        #expect(light.isOn)
        #expect(light.brightness == 70)
    }

    @Test func aLightWithoutDimmingIgnoresBrightness() {
        var plug = Light.fixture(brightness: nil)
        plug.apply(StatePatch(brightness: 50))
        #expect(plug.brightness == nil)
    }

    @Test func aLightIgnoresColorsItCantShow() {
        var whiteOnly = Light.fixture(color: .temperature(mirek: 300), supportsColor: false, mirekRange: .standard)
        whiteOnly.apply(StatePatch(color: .xy(XY(x: 0.3, y: 0.3))))
        #expect(whiteOnly.color == .temperature(mirek: 300))

        var colorOnly = Light.fixture(color: .xy(XY(x: 0.3, y: 0.3)))
        colorOnly.apply(StatePatch(color: .temperature(mirek: 300)))
        #expect(colorOnly.color == .xy(XY(x: 0.3, y: 0.3)))
    }

    @Test func aLightWithoutColorShowsWarmWhite() {
        #expect(Light.fixture(color: nil).displayColor == ColorMath.rgb(mirek: Light.warmWhiteMirek))
    }
}

struct MirekRangeTests {
    let range = MirekRange(warmest: 500, coolest: 153)

    @Test func warmestSitsAtTheStartAndCoolestAtTheEnd() {
        #expect(range.mirek(at: 0) == 500)
        #expect(range.mirek(at: 1) == 153)
        #expect(range.position(of: 500) == 0)
        #expect(range.position(of: 153) == 1)
    }

    @Test func positionsOutsideTheRangeAreClamped() {
        #expect(range.mirek(at: 1.5) == 153)
        #expect(range.position(of: 600) == 0)
    }
}

extension Light {
    static func fixture(
        id: String = "l1",
        name: String = "Lamp",
        isOn: Bool = true,
        brightness: Double? = 50,
        color: LightColor? = nil,
        supportsColor: Bool = true,
        mirekRange: MirekRange? = nil
    ) -> Light {
        Light(
            id: id, name: name, isOn: isOn, brightness: brightness, color: color,
            supportsColor: supportsColor, mirekRange: mirekRange
        )
    }
}

extension MirekRange {
    static let standard = MirekRange(warmest: 500, coolest: 153)
}
