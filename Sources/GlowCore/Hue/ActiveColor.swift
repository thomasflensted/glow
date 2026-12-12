/// The bridge reports both xy and mirek; a valid mirek means the light is in white mode.
func activeColor(_ color: ColorState?, _ temperature: ColorTemperatureState?) -> LightColor? {
    if temperature?.mirekValid == true, let mirek = temperature?.mirek {
        return .temperature(mirek: mirek)
    }
    return color?.xy.map(LightColor.xy)
}
