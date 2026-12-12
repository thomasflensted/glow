import CoreGraphics

public enum PanelPlacement {
    static let gap: CGFloat = 6
    static let margin: CGFloat = 8

    /// Centered under the menu bar icon, top edge fixed, shifted sideways to stay on screen.
    public static func frame(size: CGSize, below icon: CGRect, within screen: CGRect) -> CGRect {
        let centered = icon.midX - size.width / 2
        let x = min(max(centered, screen.minX + margin), screen.maxX - margin - size.width)
        return CGRect(x: x, y: icon.minY - gap - size.height, width: size.width, height: size.height)
    }
}
