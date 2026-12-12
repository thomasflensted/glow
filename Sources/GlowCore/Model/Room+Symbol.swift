extension Room {
    static let defaultSymbol = "lightbulb.2.fill"

    static let symbolsByArchetype = [
        "living_room": "sofa.fill",
        "lounge": "sofa.fill",
        "kitchen": "refrigerator.fill",
        "dining": "fork.knife",
        "bedroom": "bed.double.fill",
        "guest_room": "bed.double.fill",
        "kids_bedroom": "teddybear.fill",
        "nursery": "teddybear.fill",
        "bathroom": "bathtub.fill",
        "toilet": "toilet.fill",
        "office": "desktopcomputer",
        "computer": "desktopcomputer",
        "studio": "paintpalette.fill",
        "recreation": "gamecontroller.fill",
        "man_cave": "gamecontroller.fill",
        "gym": "dumbbell.fill",
        "music": "music.note",
        "tv": "tv.fill",
        "reading": "book.fill",
        "hallway": "door.left.hand.open",
        "front_door": "door.left.hand.closed",
        "staircase": "stairs",
        "downstairs": "stairs",
        "upstairs": "stairs",
        "top_floor": "house.fill",
        "attic": "house.fill",
        "home": "house.fill",
        "closet": "tshirt.fill",
        "storage": "shippingbox.fill",
        "laundry_room": "washer.fill",
        "garage": "car.fill",
        "carport": "car.fill",
        "driveway": "car.fill",
        "garden": "leaf.fill",
        "terrace": "sun.max.fill",
        "balcony": "sun.max.fill",
        "porch": "sun.max.fill",
        "barbecue": "flame.fill",
        "pool": "figure.pool.swim",
    ]

    static func symbolName(forArchetype archetype: String) -> String {
        symbolsByArchetype[archetype] ?? defaultSymbol
    }

    public var symbolName: String {
        Self.symbolName(forArchetype: archetype)
    }
}
