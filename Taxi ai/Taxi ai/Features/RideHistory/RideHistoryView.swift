import OSLog
import SwiftData
import SwiftUI

private let log = Logger(subsystem: "com.ikristof.Taxi-ai", category: "Persistence")

/// List of completed rides showing date, pickup, destination, and price.
struct RideHistoryView: View {
    @Query(sort: \CompletedRide.date, order: .reverse)
    private var rides: [CompletedRide]

    @Environment(IntelligenceService.self) private var intelligenceService

    var onDone: () -> Void

    @State private var selectedRide: CompletedRide?
    @State private var recap: RideRecap?

    /// Minimum number of rides in the last 7 days required to show a recap.
    private static let minRidesForRecap = 2

    private var recentRides: [CompletedRide] {
        guard let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: .now) else {
            return []
        }
        return rides.filter { $0.date >= weekAgo }
    }

    var body: some View {
        VStack(spacing: 0) {
            RideHistoryHeader()

            if rides.isEmpty {
                RideHistoryEmptyState()
            } else {
                if let recap {
                    WeeklyRecapBanner(recap: recap)
                }
                RideHistoryList(rides: rides, onSelectRide: { selectedRide = $0 })
            }

            RideHistoryDoneButton(color: Color.taxiGold, onDone: onDone)
        }
        .background(.gray.opacity(0.06))
        .ignoresSafeArea(edges: [.top, .bottom])
        .sheet(item: $selectedRide) { ride in
            CompletedRideDetailView(ride: ride)
            .presentationDragIndicator(.visible)
        }
        .task {
            await loadRecap()
        }
    }

    private func loadRecap() async {
        let recent = recentRides
        guard recent.count >= Self.minRidesForRecap else {
            recap = nil
            return
        }
        let inputs = recent.map { ride in
            RecapRideInput(
                destination: ride.destinationName,
                priceDisplay: ride.totalPrice.formatted(.currency(code: ride.currencyCode)),
                starRating: ride.starRating
            )
        }
        recap = await intelligenceService.weeklyRecap(from: inputs)
    }
}

// MARK: - Header

/// Top bar with title.
private struct RideHistoryHeader: View {
    var body: some View {
        HStack {
            Text("Ride History")
                .font(.title2.bold())

            Spacer()
        }
        .topChromePadding()
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .background(.background)
    }
}

// MARK: - Done Button

/// Golden done button pinned to the bottom of the screen.
private struct RideHistoryDoneButton: View {
    var color: Color
    var onDone: () -> Void

    var body: some View {
        Button(action: onDone) {
            Text("Done")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(color, in: .rect(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 16)
        .background(.background)
    }
}

// MARK: - Empty State

/// Shown when there are no completed rides yet.
private struct RideHistoryEmptyState: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "car")
                .font(.largeTitle)
                .foregroundStyle(.secondary)

            Text("No rides yet")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("Your completed rides will appear here.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Ride List

/// Scrollable list of completed ride rows with swipe-to-delete support.
private struct RideHistoryList: View {
    @Environment(\.modelContext) private var modelContext

    var rides: [CompletedRide]
    var onSelectRide: (CompletedRide) -> Void

    var body: some View {
        List {
            ForEach(rides) { ride in
                Button {
                    onSelectRide(ride)
                } label: {
                    RideHistoryRow(ride: ride)
                }
                .buttonStyle(.plain)
                .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        deleteRide(ride)
                    } label: {
                        Label("Delete", systemImage: "trash")
                    }
                }
            }
        }
        .listStyle(.plain)
        .scrollIndicators(.hidden)
    }

    private func deleteRide(_ ride: CompletedRide) {
        modelContext.delete(ride)
        do {
            try modelContext.save()
        } catch {
            log.error("Failed to delete ride: \(error.localizedDescription, privacy: .public)")
        }
    }
}

// MARK: - Ride Row

/// A single ride entry showing date, pickup, destination, and price.
private struct RideHistoryRow: View {
    var ride: CompletedRide

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Date
            Text(ride.date, format: .dateTime.month(.abbreviated).day().year().hour().minute())
                .font(.caption)
                .foregroundStyle(.secondary)

            // Star rating (shown only if the rider submitted a rating)
            if let stars = ride.starRating {
                HStack(spacing: 2) {
                    ForEach(1...5, id: \.self) { index in
                        Image(systemName: index <= stars ? "star.fill" : "star")
                            .font(.caption2)
                            .foregroundStyle(index <= stars ? Color.ratingAmber : .gray.opacity(0.3))
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Rated \(stars) out of 5 stars")
            }

            // Route
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 4) {
                    // Pickup
                    HStack(spacing: 6) {
                        Image(systemName: "circle")
                            .font(.system(size: 8))
                            .foregroundStyle(.secondary)

                        Text(ride.pickupName)
                            .font(.subheadline)
                            .lineLimit(1)
                    }

                    // Destination
                    HStack(spacing: 6) {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 8))
                            .foregroundStyle(.primary)

                        Text(ride.destinationName)
                            .font(.subheadline.weight(.medium))
                            .lineLimit(1)
                    }
                }

                Spacer()

                // Price (including tip)
                Text(ride.totalPrice, format: .currency(code: ride.currencyCode))
                    .font(.headline)
            }

            if let summary = ride.aiSummary, !summary.isEmpty {
                Text(summary)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .background(.background, in: .rect(cornerRadius: 12))
    }
}
