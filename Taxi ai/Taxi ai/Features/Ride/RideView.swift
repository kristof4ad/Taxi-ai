import MapKit
import SwiftUI

/// Active ride screen showing the map with destination header and action buttons.
/// Provides a consistent layout matching the rest of the app.
struct RideView: View {
    @Bindable var viewModel: TripViewModel
    var onArrived: () -> Void
    var onCancel: () -> Void
    var onShowRideHistory: () -> Void

    @State private var isMenuPresented = false
    @State private var showEditTrip = false

    var body: some View {
        ZStack {
            IllustratedScreenLayout(viewModel: viewModel) {
                RideTopSection(viewModel: viewModel, isMenuPresented: $isMenuPresented)
            } illustration: {
                RideMapSection(
                    viewModel: viewModel,
                    isMenuPresented: $isMenuPresented
                )
            } actions: {
                RideActionButtons(onEditTrip: { showEditTrip = true })
            }
            .background(.background)
            .ignoresSafeArea(edges: [.top, .bottom])

            AppMenuOverlay(
                isPresented: $isMenuPresented,
                ridePhase: .riding,
                onCancel: onCancel,
                onShowRideHistory: onShowRideHistory
            )
        }
        .onAppear {
            viewModel.startRide()
        }
        .onChange(of: viewModel.simulationState) { _, newState in
            if newState == .completed {
                withAnimation {
                    onArrived()
                }
            }
        }
        .sheet(isPresented: $showEditTrip, onDismiss: {
            viewModel.simulationEngine.resume()
        }, content: {
            if let origin = viewModel.currentRouteOrigin {
                EditTripView(
                    tripViewModel: viewModel,
                    viewModel: EditTripViewModel(
                        locationService: viewModel.locationService,
                        currencyService: viewModel.currencyService,
                        originalPrice: viewModel.estimatedPrice,
                        routeOrigin: origin,
                        distanceAlreadyDriven: viewModel.totalDistanceDriven,
                        minimumPrice: viewModel.minimumRidePrice
                    ),
                    onConfirm: { showEditTrip = false },
                    onDismiss: { showEditTrip = false }
                )
            }
        })
        .onChange(of: showEditTrip) { _, isShowing in
            if isShowing {
                viewModel.simulationEngine.pause()
            }
        }
    }
}

// MARK: - Top Section

/// Destination heading.
private struct RideTopSection: View {
    var viewModel: TripViewModel
    @Binding var isMenuPresented: Bool

    /// On wide displays the map moves to the leading half, so the menu button
    /// sits above the heading here, in the screen's top-trailing corner.
    @Environment(\.isMapPanelSideBySide) private var showsMapBeside

    var body: some View {
        VStack(spacing: 12) {
            if showsMapBeside {
                AppMenuButton(isPresented: $isMenuPresented)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }

            VStack(spacing: 4) {
                Text("Heading to")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                Text(viewModel.destinationName ?? "Destination")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(Color.taxiGold)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 300)
            }
        }
        .frame(maxWidth: .infinity)
        .topChromePadding()
        .padding(.bottom, 16)
        .padding(.horizontal, 16)
    }
}

// MARK: - Map Section

/// Interactive map displaying the route, destination, and simulation position.
private struct RideMapSection: View {
    @Bindable var viewModel: TripViewModel
    @Binding var isMenuPresented: Bool

    /// On wide displays the trip map fills the leading half of the screen, so
    /// this section keeps only its buttons.
    @Environment(\.isMapPanelSideBySide) private var showsMapBeside

    var body: some View {
        ZStack(alignment: .topTrailing) {
            if showsMapBeside {
                // Only one map may drive the trip's camera at a time; this
                // keeps the column's height without a second map.
                Color.clear
            } else {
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

                    if let position = viewModel.simulationEngine.currentPosition {
                        Annotation("", coordinate: position) {
                            CarMarkerView(bearing: viewModel.simulationEngine.currentBearing)
                        }
                    }
                }
                .mapStyle(.standard)
                .mapControls {}
                .restoresTripCamera(viewModel)
                .clipShape(.rect(cornerRadius: 16))
            }

            VStack(spacing: 12) {
                if !showsMapBeside {
                    AppMenuButton(isPresented: $isMenuPresented)
                }
                RideRouteButton(action: viewModel.recenterRideCamera)
            }
            .padding(.top, showsMapBeside ? 0 : 12)
            .padding(.trailing, showsMapBeside ? 0 : 12)
        }
        .padding(.horizontal, 16)
    }
}

// MARK: - Route Button

/// Button that recenters the map to show the full ride route.
private struct RideRouteButton: View {
    var action: () -> Void

    var body: some View {
        Button("Route", systemImage: "point.topright.arrow.triangle.backward.to.point.bottomleft.scurvepath", action: action)
            .labelStyle(.iconOnly)
            .font(.title3)
            .foregroundStyle(.primary)
            .frame(width: 44, height: 44)
            .contentShape(.rect(cornerRadius: 22))
            .background(.background, in: .rect(cornerRadius: 22))
            .shadow(color: .black.opacity(0.1), radius: 4, y: 2)
            .buttonStyle(.plain)
    }
}

// MARK: - Action Buttons

/// Edit Trip and Lock buttons at the bottom.
private struct RideActionButtons: View {
    var onEditTrip: () -> Void

    @State private var isLocked = true
    @Environment(\.soundPlayer) private var soundPlayer

    var body: some View {
        HStack(spacing: 12) {
            RideActionButton(title: "Edit Trip", icon: "pencil", action: onEditTrip)
            RideActionButton(
                title: isLocked ? "Lock" : "Unlock",
                icon: isLocked ? "lock" : "lock.open",
                action: {
                    soundPlayer?.playLock()
                    isLocked.toggle()
                }
            )
        }
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 16)
    }
}

// MARK: - Action Button

private struct RideActionButton: View {
    var title: String
    var icon: String?
    var action: (() -> Void)?

    var body: some View {
        Button {
            action?()
        } label: {
            HStack(spacing: 8) {
                if let icon {
                    Image(systemName: icon)
                        .font(.body)
                }

                Text(title)
                    .font(.subheadline.bold())
            }
            .foregroundStyle(.primary)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .contentShape(.rect(cornerRadius: 12))
            .overlay {
                RoundedRectangle(cornerRadius: 12)
                    .stroke(.quaternary, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }
}
