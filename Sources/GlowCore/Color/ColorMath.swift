import Foundation

/// Conversions use the wide-gamut matrices from the Hue developer docs.
public enum ColorMath {
    public static func xy(hue: Double) -> XY {
        xy(rgb(hue: hue))
    }

    public static func xy(_ rgb: RGB) -> XY {
        let red = linear(rgb.red), green = linear(rgb.green), blue = linear(rgb.blue)
        let x = red * 0.664511 + green * 0.154324 + blue * 0.162028
        let y = red * 0.283881 + green * 0.668433 + blue * 0.047685
        let z = red * 0.000088 + green * 0.072310 + blue * 0.986039
        let sum = x + y + z
        return XY(x: x / sum, y: y / sum)
    }

    public static func rgb(_ xy: XY) -> RGB {
        let x = xy.x / xy.y
        let z = (1 - xy.x - xy.y) / xy.y
        let red = max(x * 1.656492 - 0.354851 - z * 0.255038, 0)
        let green = max(-x * 0.707196 + 1.655397 + z * 0.036152, 0)
        let blue = max(x * 0.051713 - 0.121364 + z * 1.011530, 0)
        let peak = max(red, green, blue)
        return RGB(red: gamma(red / peak), green: gamma(green / peak), blue: gamma(blue / peak))
    }

    public static func hue(of rgb: RGB) -> Double {
        let peak = max(rgb.red, rgb.green, rgb.blue)
        let spread = peak - min(rgb.red, rgb.green, rgb.blue)
        guard spread > 0 else { return 0 }
        let sector: Double = switch peak {
        case rgb.red: (rgb.green - rgb.blue) / spread
        case rgb.green: (rgb.blue - rgb.red) / spread + 2
        default: (rgb.red - rgb.green) / spread + 4
        }
        let hue = sector / 6
        return hue < 0 ? hue + 1 : hue
    }

    /// Tanner Helland's blackbody approximation.
    public static func rgb(mirek: Int) -> RGB {
        let t = 1_000_000 / Double(mirek) / 100
        let red = t <= 66 ? 255 : 329.698727446 * pow(t - 60, -0.1332047592)
        let green = t <= 66
            ? 99.4708025861 * log(t) - 161.1195681661
            : 288.1221695283 * pow(t - 60, -0.0755148492)
        let blue = t >= 66 ? 255 : t <= 19 ? 0 : 138.5177312231 * log(t - 10) - 305.0447927307
        return RGB(red: unit(red / 255), green: unit(green / 255), blue: unit(blue / 255))
    }

    public static func rgb(hue: Double) -> RGB {
        let scaled = (hue - hue.rounded(.down)) * 6
        let rising = scaled - scaled.rounded(.down)
        return switch Int(scaled) {
        case 0: RGB(red: 1, green: rising, blue: 0)
        case 1: RGB(red: 1 - rising, green: 1, blue: 0)
        case 2: RGB(red: 0, green: 1, blue: rising)
        case 3: RGB(red: 0, green: 1 - rising, blue: 1)
        case 4: RGB(red: rising, green: 0, blue: 1)
        default: RGB(red: 1, green: 0, blue: 1 - rising)
        }
    }

    /// 0 for orange, the warmest-looking hue, rising to 1 for azure, the coolest.
    public static func coolness(ofHue hue: Double) -> Double {
        (1 - cos(2 * .pi * (hue - 0.08))) / 2
    }

    public static func average(_ colors: [RGB]) -> RGB? {
        guard !colors.isEmpty else { return nil }
        let count = Double(colors.count)
        return RGB(
            red: colors.map(\.red).reduce(0, +) / count,
            green: colors.map(\.green).reduce(0, +) / count,
            blue: colors.map(\.blue).reduce(0, +) / count
        )
    }

    private static func linear(_ value: Double) -> Double {
        value > 0.04045 ? pow((value + 0.055) / 1.055, 2.4) : value / 12.92
    }

    private static func gamma(_ value: Double) -> Double {
        value <= 0.0031308 ? 12.92 * value : 1.055 * pow(value, 1 / 2.4) - 0.055
    }

    private static func unit(_ value: Double) -> Double {
        min(max(value, 0), 1)
    }
}
