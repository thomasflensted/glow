extension Home {
    mutating func apply(_ event: HueEvent) {
        for update in event.data {
            switch update.type {
            case .light:
                lights[update.id]?.apply(update.patch)
            case .scene:
                if let status = update.status {
                    setScene(update.id, isActive: status.isActive)
                }
            default:
                break
            }
        }
    }
}
