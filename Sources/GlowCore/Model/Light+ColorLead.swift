extension [Light] {
    /// A room's color follows its color bulbs, since white ones can only follow along.
    func colorBulbsFirst() -> [Light] {
        sorted { $0.supportsColor && !$1.supportsColor }
    }
}
