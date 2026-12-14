extension RoomScene {
    static let defaultSymbol = "sparkles"

    /// Hue gives scenes pictures rather than symbols, so the name picks one. Earlier words win: "Movie night" is a movie.
    static let symbolsByNameWord = [
        ("movie", "tv.fill"),
        ("tv", "tv.fill"),
        ("read", "book.fill"),
        ("night", "moon.fill"),
        ("rest", "moon.zzz.fill"),
        ("dim", "sun.min.fill"),
        ("bright", "sun.max.fill"),
        ("concentrat", "brain.head.profile"),
        ("focus", "brain.head.profile"),
        ("energ", "bolt.fill"),
        ("relax", "cup.and.saucer.fill"),
        ("dinner", "fork.knife"),
        ("sunset", "sunset.fill"),
    ]

    public var symbolName: String {
        let lowercased = name.lowercased()
        return Self.symbolsByNameWord.first { lowercased.contains($0.0) }?.1 ?? Self.defaultSymbol
    }
}
