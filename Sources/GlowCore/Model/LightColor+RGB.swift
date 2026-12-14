extension LightColor {
    var rgb: RGB {
        switch self {
        case .xy(let xy): ColorMath.rgb(xy)
        case .temperature(let mirek): ColorMath.rgb(mirek: mirek)
        }
    }
}
