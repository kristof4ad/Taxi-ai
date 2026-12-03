import SwiftUI

/// Keeps a screen's content together in the trailing half of a wide space and
/// fills the leading half with other content, such as a map.
///
/// In compact or tall spaces the content takes the whole space and the leading
/// content is not shown. In wide regular-width spaces such as iPhone Duo's
/// inner display in landscape, the content starts after the fold, so it reads
/// the same as on a phone and no control straddles the hinge. Descendants can
/// read `isMapPanelSideBySide` to tell which arrangement is in use.
struct TrailingColumnLayout<Leading: View, Content: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var geometry = FoldAwareGeometry()

    @ViewBuilder var leading: Leading
    @ViewBuilder var content: Content

    private var arrangement: MapPanelArrangement {
        .make(for: geometry, horizontalSizeClass: horizontalSizeClass)
    }

    var body: some View {
        content
            .environment(\.isMapPanelSideBySide, arrangement.isSideBySide)
            .padding(.leading, leadingInset)
            .frame(maxWidth: .infinity)
            .background(alignment: .leading) {
                if case let .sideBySide(leadingWidth, _) = arrangement {
                    leading
                        .frame(width: leadingWidth)
                        .ignoresSafeArea()
                }
            }
            .onGeometryChange(for: FoldAwareGeometry.self) { proxy in
                FoldAwareGeometry(proxy)
            } action: { newValue in
                geometry = newValue
            }
    }

    /// Width taken by the leading content and the fold in a wide space.
    private var leadingInset: CGFloat {
        switch arrangement {
        case .stacked:
            0
        case let .sideBySide(leadingWidth, gap):
            leadingWidth + gap
        }
    }
}
