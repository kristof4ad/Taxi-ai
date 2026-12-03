import MapKit
import SwiftUI

/// Map of the current trip: the route, the destination and the car.
///
/// Shown beside the in-car screens on wide displays. It shares the trip's
/// camera, so it stays where the previous screen left it and follows the ride.
struct TripMapView: View {
    @Bindable var viewModel: TripViewModel

    /// Where the car is: on the route during the ride, otherwise where it
    /// stopped for drop-off or pickup.
    private var carPosition: CLLocationCoordinate2D? {
        viewModel.simulationEngine.currentPosition
            ?? viewModel.dropOffLocation
            ?? viewModel.pickupStopLocation
    }

    var body: some View {
        Map(position: $viewModel.cameraPosition) {
            if let destination = viewModel.destination {
                Annotation("Destination", coordinate: destination) {
                    DestinationMarkerView()
                }
            }

            if let route = viewModel.route {
                MapPolyline(route)
                    .stroke(.blue, lineWidth: 5)
            }

            if let carPosition {
                Annotation("Car", coordinate: carPosition) {
                    CarMarkerView(bearing: viewModel.simulationEngine.currentBearing)
                }
                .annotationTitles(.hidden)
            }
        }
        .mapStyle(.standard)
        .mapControls {}
        .restoresTripCamera(viewModel)
    }
}
