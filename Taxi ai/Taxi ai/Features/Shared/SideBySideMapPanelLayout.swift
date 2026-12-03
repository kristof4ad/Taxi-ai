import SwiftUI

/// Places the first subview (the map) on the leading side at a fixed width
/// and the second subview (the panel) in the remaining space after a gap.
nonisolated struct SideBySideMapPanelLayout: Layout {
    var mapWidth: CGFloat
    var gap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 2 else { return }
        let panelWidth = max(bounds.width - mapWidth - gap, 0)
        subviews[0].place(
            at: bounds.origin,
            proposal: ProposedViewSize(width: mapWidth, height: bounds.height)
        )
        subviews[1].place(
            at: CGPoint(x: bounds.minX + mapWidth + gap, y: bounds.minY),
            proposal: ProposedViewSize(width: panelWidth, height: bounds.height)
        )
    }
}
