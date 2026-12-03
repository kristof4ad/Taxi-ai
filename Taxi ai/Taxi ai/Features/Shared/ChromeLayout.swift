import CoreGraphics

/// Placement maths for floating controls on screens whose content extends
/// under the top safe area (maps, full-bleed backgrounds).
///
/// The top inset differs per device and, on iPhone Duo, per display and pose,
/// so it is measured at the root and passed in rather than hard-coded.
nonisolated enum ChromeLayout {
    /// Smallest gap between the top edge and a floating control, used when the
    /// display reports little or no top safe-area inset.
    static let minimumTopPadding: CGFloat = 16

    /// Distance from the top of the safe area to the menu card, when the menu
    /// button sits directly below the safe-area edge.
    static let menuCardOffset: CGFloat = 62

    /// Top padding for a control inside a container that ignores the top safe area.
    static func topPadding(safeAreaTop: CGFloat) -> CGFloat {
        max(safeAreaTop, minimumTopPadding)
    }

    /// Height of the floating menu button.
    static let menuButtonHeight: CGFloat = 44

    /// Top padding for a panel that reaches the top edge and carries the menu
    /// button in its top-trailing corner: room for the button plus a gap.
    static func panelTopPadding(safeAreaTop: CGFloat) -> CGFloat {
        topPadding(safeAreaTop: safeAreaTop) + menuButtonHeight + 8
    }

    /// Top padding for the menu card, which is laid out inside the safe area
    /// and must stay below the menu button placed with ``topPadding(safeAreaTop:)``.
    static func menuCardTopPadding(safeAreaTop: CGFloat) -> CGFloat {
        topPadding(safeAreaTop: safeAreaTop) - safeAreaTop + menuCardOffset
    }
}
