import SwiftUI

/// How a screen arranges its main content and its controls in the available space.
nonisolated enum MapPanelArrangement: Equatable, Sendable {
    /// One column: phones, and any space taller than it is wide.
    case stacked
    /// Two columns: a leading one of `leadingWidth`, then `gap`, then the
    /// trailing column, which holds the controls.
    case sideBySide(leadingWidth: CGFloat, gap: CGFloat)

    /// Widest the trailing column gets when there is no fold to align with.
    static let maximumTrailingWidth: CGFloat = 440

    var isSideBySide: Bool {
        self != .stacked
    }

    /// Picks the arrangement for the available space.
    ///
    /// Side by side needs a regular width and a space wider than it is tall
    /// (iPhone Duo's inner display in landscape, iPad in landscape). When a
    /// vertical fold crosses the space, the leading column ends where the fold
    /// starts and the trailing one begins after it, so neither sits in the fold.
    static func make(
        for geometry: FoldAwareGeometry,
        horizontalSizeClass: UserInterfaceSizeClass?
    ) -> MapPanelArrangement {
        let size = geometry.size
        guard horizontalSizeClass == .regular, size.width > size.height else {
            return .stacked
        }
        if let fold = geometry.verticalFold, fold.lowerBound > 0, fold.upperBound < size.width {
            return .sideBySide(leadingWidth: fold.lowerBound, gap: fold.upperBound - fold.lowerBound)
        }
        let trailingWidth = min(size.width / 2, maximumTrailingWidth)
        return .sideBySide(leadingWidth: size.width - trailingWidth, gap: 0)
    }
}
