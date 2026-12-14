extension Home {
    mutating func apply(_ event: HueEvent) {
        for update in event.data {
            switch update.type {
            case "light": lights[update.id]?.apply(update.patch)
            case "scene": update.status.map { setScene(update.id, isActive: $0.isActive) }
            default: break
            }
        }
    }
}
