import SwiftUI

/// Container for screens made of a header, an illustration and a row of actions.
///
/// The three are always stacked. In wide regular-width spaces such as iPhone
/// Duo's inner display in landscape, the stack is kept together in the
/// trailing half, starting after the fold, and the leading half stays empty,
/// so the screen reads the same as on a phone and no control straddles the hinge.
struct IllustratedScreenLayout<Header: View, Illustration: View, Actions: View>: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var geometry = FoldAwareGeometry()

    @ViewBuilder var header: Header
    @ViewBuilder var illustration: Illustration
    @ViewBuilder var actions: Actions

    /// Width left empty on the leading side in a wide space.
    private var leadingInset: CGFloat {
        switch MapPanelArrangement.make(for: geometry, horizontalSizeClass: horizontalSizeClass) {
        case .stacked:
            0
        case let .sideBySide(leadingWidth, gap):
            leadingWidth + gap
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            illustration
            actions
        }
        .padding(.leading, leadingInset)
        .frame(maxWidth: .infinity)
        .onGeometryChange(for: FoldAwareGeometry.self) { proxy in
            FoldAwareGeometry(proxy)
        } action: { newValue in
            geometry = newValue
        }
    }
}
