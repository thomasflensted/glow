extension Home {
    mutating func apply(_ event: HueEvent) {
        for update in event.data where update.type == "light" {
            lights[update.id]?.apply(update.patch)
        }
    }
}
