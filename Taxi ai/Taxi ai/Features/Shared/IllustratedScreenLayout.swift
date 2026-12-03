import SwiftUI

/// Container for the in-car screens, made of a header, an illustration and a
/// row of actions.
///
/// The three are always stacked. In wide regular-width spaces the stack is
/// kept together in the trailing half and the leading half shows the trip map.
struct IllustratedScreenLayout<Header: View, Illustration: View, Actions: View>: View {
    /// The trip shown on the map in the leading half of a wide space.
    var viewModel: TripViewModel
    @ViewBuilder var header: Header
    @ViewBuilder var illustration: Illustration
    @ViewBuilder var actions: Actions

    var body: some View {
        TrailingColumnLayout {
            TripMapView(viewModel: viewModel)
        } content: {
            VStack(spacing: 0) {
                header
                illustration
                actions
            }
        }
    }
}
