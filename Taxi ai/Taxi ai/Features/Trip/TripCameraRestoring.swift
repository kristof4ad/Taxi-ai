import MapKit
import SwiftUI

/// Keeps the trip map's view when one `Map` replaces another.
///
/// The ride screens swap maps when the layout changes (for example when an
/// iPhone Duo is unfolded). After the user pans or zooms, the shared camera
/// position only records that the user moved the map, not where to, so a
/// replacement map would fall back to its default view. This records the
/// camera each map last showed and hands it to the next map as it appears.
struct TripCameraRestoring: ViewModifier {
    var viewModel: TripViewModel

    func body(content: Content) -> some View {
        content
            .onMapCameraChange(frequency: .onEnd) { context in
                viewModel.lastRenderedCamera = context.camera
            }
            .onAppear {
                if viewModel.cameraPosition.positionedByUser, let camera = viewModel.lastRenderedCamera {
                    viewModel.cameraPosition = .camera(camera)
                }
            }
    }
}

extension View {
    /// Carries the user's map view over when this map replaces another trip map.
    func restoresTripCamera(_ viewModel: TripViewModel) -> some View {
        modifier(TripCameraRestoring(viewModel: viewModel))
    }
}
