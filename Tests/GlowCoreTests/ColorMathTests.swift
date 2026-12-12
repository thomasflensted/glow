import Testing
@testable import GlowCore

struct ColorMathTests {
    @Test func pureRedMapsToTheHueRedPoint() {
        let xy = ColorMath.xy(hue: 0)
        #expect(abs(xy.x - 0.7006) < 0.001)
        #expect(abs(xy.y - 0.2993) < 0.001)
    }

    @Test(arguments: [0.0, 0.1, 0.25, 0.4, 0.6, 0.8, 0.95])
    func hueSurvivesTheRoundTripThroughXY(hue: Double) {
        let back = ColorMath.hue(of: ColorMath.rgb(ColorMath.xy(hue: hue)))
        let distance = abs(back - hue)
        #expect(min(distance, 1 - distance) < 0.01)
    }

    @Test func xyIsShownAtFullBrightness() {
        let white = ColorMath.rgb(XY(x: 0.3127, y: 0.329))
        #expect(abs(max(white.red, white.green, white.blue) - 1) < 0.0001)
        #expect(min(white.red, white.green, white.blue) > 0.8)
    }

    @Test func warmWhiteIsRedderThanCoolWhite() {
        let warm = ColorMath.rgb(mirek: 500)
        let cool = ColorMath.rgb(mirek: 153)
        #expect(warm.blue < cool.blue)
        #expect(warm.red >= cool.red)
    }

    @Test func averageBlendsColors() {
        let average = ColorMath.average([RGB(red: 1, green: 0, blue: 0), RGB(red: 0, green: 0, blue: 1)])
        #expect(average == RGB(red: 0.5, green: 0, blue: 0.5))
    }

    @Test func averageOfNothingIsNil() {
        #expect(ColorMath.average([]) == nil)
    }
}
