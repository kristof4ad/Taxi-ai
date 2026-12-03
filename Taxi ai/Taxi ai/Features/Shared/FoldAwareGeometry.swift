import SwiftUI

/// The size of a measured view and, on a foldable device, where a vertical
/// fold crosses it. Values are in the measured view's own coordinates.
nonisolated struct FoldAwareGeometry: Equatable, Sendable {
    var size: CGSize = .zero
    /// Horizontal extent of a vertical fold, or `nil` when there is none.
    /// Reported while the device is flat too, so layouts don't jump when it folds.
    var verticalFold: ClosedRange<CGFloat>?
}

extension FoldAwareGeometry {
    nonisolated init(_ proxy: GeometryProxy) {
        // `proxy.size` already excludes the safe area, and reserved-region
        // frames are already local: nothing to subtract.
        size = proxy.size
        if #available(iOS 27.1, *) {
            let fold = proxy.reservedRegions(kind: .division, options: .includeInactive)
                .first { $0.frame.height > $0.frame.width }
            verticalFold = fold.map { $0.frame.minX...$0.frame.maxX }
        }
    }
}
