import SwiftUI

public enum Motion {
    /// For changes that resize the panel.
    public static let resize = Animation.snappy(duration: 0.2)
    /// How long `resize` takes to come to rest, which is longer than its nominal duration.
    public static let resizeSettleTime = Duration.milliseconds(350)
}
