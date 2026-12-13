import SwiftUI

enum Motion {
    /// For changes that resize the panel.
    static let resize = Animation.snappy(duration: 0.2)
    /// How long `resize` takes to come to rest, which is longer than its nominal duration.
    static let resizeSettleTime = Duration.milliseconds(350)
}
